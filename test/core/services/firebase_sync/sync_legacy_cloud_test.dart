import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/tags/tags_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/date-utils/periodicity.dart';
import 'package:nitido/core/services/ai/ai_credentials_store.dart';
import 'package:nitido/core/services/ai/ai_provider_type.dart';
import 'package:nitido/core/services/attachments/attachment_model.dart';
import 'package:nitido/core/services/attachments/attachments_service.dart';
import 'package:nitido/core/services/auto_import/binance/binance_credentials_store.dart';
import 'package:nitido/core/services/firebase_credentials_cipher.dart';
import 'package:nitido/core/services/firebase_sync_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/app_database.dart';
import '../../../support/memory_cloud.dart';

/// What the previous versions left in the cloud, and in the phones.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late MemoryCloud cloud;

  void putAccount(String id, {String currency = 'USD', String? name}) =>
      cloud.put('accounts', id, {
        'id': id,
        'name': name ?? id,
        'iniValue': 100,
        'date': '2020-01-01T00:00:00.000',
        'description': null,
        'type': 'normal',
        'iconId': 'icon',
        'displayOrder': 0,
        'color': null,
        'closingDate': null,
        'currencyId': currency,
        'iban': null,
        'swift': null,
        'updatedBy': 'someone@example.com',
      });

  void putTransaction(
    String id,
    num value, {
    String account = 'account',
    String type = 'expense',
    String category = 'C19',
    Map<String, dynamic> more = const {},
  }) => cloud.put('transactions', id, {
    'id': id,
    'date': '2026-01-02T03:04:00.000',
    'accountID': account,
    'receivingAccountID': null,
    'value': value,
    'valueInDestiny': null,
    'title': null,
    'notes': null,
    'type': type,
    'status': null,
    'categoryID': category,
    'isHidden': false,
    'exchangeRateApplied': null,
    'exchangeRateSource': null,
    'intervalEach': null,
    'intervalPeriod': null,
    'endDate': null,
    'remainingTransactions': null,
    'updatedBy': 'someone@example.com',
    ...more,
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    cloud = MemoryCloud();
  });

  group('the first synchronization of a phone that was already used', () {
    late Device phone;

    setUp(() async {
      phone = await Device.create(cloud);
      addTearDown(phone.close);
      await phone.addAccount('account', trackedSince: DateTime(2025, 6));
      await phone.addTransaction('same', -1, 'account');
      await phone.addTransaction(
        'changed offline',
        -200,
        'account',
        // Later than what the cloud has
        change: (e) => e.copyWith(modifiedAt: Value(DateTime.utc(2026, 1, 2))),
      );
      await phone.addTransaction('never uploaded', -3, 'account');
      await phone.addTransaction(
        'recurrent',
        -30,
        'account',
        change: (e) => e.copyWith(
          intervalPeriod: const Value(Periodicity.month),
          intervalEach: const Value(1),
        ),
      );
      await phone.addTransaction('changed in other', -5, 'account');

      putAccount('account');
      putTransaction('same', -1);
      putTransaction('changed offline', -20);
      putTransaction(
        'recurrent',
        -30,
        more: {'intervalPeriod': 'month', 'intervalEach': 1},
      );
      await phone.forgetSync();
      putTransaction('changed in other', -50);
      putTransaction('of other', -6);
    });

    test('keeps the newest of each one, and loses nothing', () async {
      final result = await phone.sync.syncNow();
      expect(result.isComplete, isTrue, reason: '$result');

      const expected = {
        'same': -1.0,
        'changed offline': -200.0,
        'never uploaded': -3.0,
        'recurrent': -30.0,
        'changed in other': -50.0,
        'of other': -6.0,
      };
      expect(await phone.transactions(), expected);
      expect(await phone.pending(), 0);

      final other = await Device.create(cloud);
      addTearDown(other.close);
      await other.sync.syncNow();
      expect(await other.transactions(), expected);
      expect(
        (await other.transaction('recurrent')).intervalPeriod,
        Periodicity.month,
      );
      expect(
        (await other.db.select(other.db.accounts).getSingle()).trackedSince,
        DateTime(2025, 6),
      );
    });

    test('goes on if it is cut, without going back', () async {
      cloud.writesLeft = 0;
      expect((await phone.sync.syncNow()).status, SyncStatus.offline);
      cloud.writesLeft = null;

      await phone.db.customStatement(
        "UPDATE transactions SET value = -7 WHERE id = 'of other'",
      );
      expect((await phone.sync.syncNow()).status, SyncStatus.done);
      expect(cloud['transactions/changed offline']!['value'], -200);
      expect(cloud['transactions/of other']!['value'], -7);
      expect(cloud['transactions/never uploaded'], isNotNull);
    });

    test('does not upload again what is the same', () async {
      await phone.sync.syncNow();
      expect(cloud['transactions/same'], isNot(contains('device')));
      expect(cloud['transactions/recurrent'], isNot(contains('device')));
      expect(cloud['accounts/account'], contains('trackedSince'));
    });
  });

  test('a phone without session before the update has no owner', () async {
    final phone = await Device.create(cloud, isOwner: false);
    addTearDown(phone.close);
    Future<void> update() => phone.db.customStatement(
      "INSERT OR REPLACE INTO appData VALUES ('syncOwner', '?')",
    );

    await update();
    phone.uid = null;
    expect((await phone.sync.syncNow()).status, SyncStatus.signedOut);
    phone.uid = 'me';
    expect(await phone.sync.ownerUid, isNull);
    expect((await phone.sync.syncNow()).status, SyncStatus.notOwner);

    // With a session, it is from its user
    await update();
    expect(await phone.sync.ownerUid, isNull);
    expect((await phone.sync.syncNow()).status, SyncStatus.done);
    expect(await phone.sync.ownerUid, 'me');
  });

  test('the settings that were in one document', () async {
    cloud.put('userSettings', 'all', {
      'values': {
        'preferredCurrency': 'VES',
        'autoImportEnabled': '1',
        'notASetting': 'x',
        'biometricEnabled': '1',
      },
      'updatedBy': 'someone@example.com',
    });
    final phone = await Device.create(cloud);
    addTearDown(phone.close);
    await phone.sync.syncNow();

    final settings = {
      for (final row in await phone.db.select(phone.db.userSettings).get())
        row.settingKey: row.settingValue,
    };
    expect(settings, {SettingKey.preferredCurrency: 'VES'});

    // The new documents are better than the old one
    await phone.db.customStatement(
      "UPDATE userSettings SET settingValue = 'USD'",
    );
    await phone.sync.syncNow();
    final other = await Device.create(cloud);
    addTearDown(other.close);
    await other.sync.syncNow();
    expect(
      (await other.db.select(other.db.userSettings).getSingle()).settingValue,
      'USD',
    );
  });

  test('a subcategory with its own color', () async {
    for (final (id, parent) in [('child', 'parent'), ('parent', null)]) {
      cloud.put('categories', id, {
        'id': id,
        'name': id,
        'iconId': 'icon',
        'displayOrder': 0,
        'color': 'ff0000',
        'type': 'E',
        'parentCategoryID': parent,
      });
    }
    final phone = await Device.create(cloud);
    addTearDown(phone.close);
    expect((await phone.sync.syncNow()).isComplete, isTrue);

    final child = await (phone.db.select(
      phone.db.categories,
    )..where((row) => row.id.equals('child'))).getSingle();
    expect(child.parentCategoryID, 'parent');
    expect(child.color, isNull);
  });

  test('amounts and rates with the mistakes of before', () async {
    putAccount('account', currency: 'VES');
    putAccount('dollars');
    putTransaction(
      'expense',
      -5000,
      more: {'exchangeRateApplied': 500, 'exchangeRateSource': 'bcv'},
    );
    putTransaction(
      'transfer',
      -10,
      account: 'dollars',
      type: 'transfer',
      more: {
        'receivingAccountID': 'account',
        'categoryID': null,
        'valueInDestiny': 5000,
      },
    );
    cloud.put('exchangeRates', 'rate', {
      'id': 'rate',
      'date': '2026-01-02T00:00:00.000',
      'currencyCode': 'VES',
      'exchangeRate': 500,
      'source': 'bcv',
    });

    final phone = await Device.create(cloud);
    addTearDown(phone.close);
    expect((await phone.sync.syncNow()).isComplete, isTrue);

    expect((await phone.transaction('expense')).exchangeRateApplied, 0.002);
    expect((await phone.transaction('transfer')).value, 10);
    expect(
      (await phone.db.select(phone.db.exchangeRates).getSingle()).exchangeRate,
      0.002,
    );
  });

  test('a transfer without the amount received keeps the balances', () async {
    putAccount('account', currency: 'VES');
    putAccount('dollars');
    // As the old version uploaded it: it took the amount sent as received
    putTransaction(
      'transfer',
      5,
      type: 'transfer',
      more: {'receivingAccountID': 'dollars', 'categoryID': null},
    );

    final phone = await Device.create(cloud);
    addTearDown(phone.close);
    await phone.addAccount('account', currency: 'VES');
    await phone.addAccount('dollars');
    // As the migration v30 left it
    await phone.addTransaction(
      'transfer',
      5,
      'account',
      to: 'dollars',
      change: (e) => e.copyWith(
        valueInDestiny: const Value(5),
        exchangeRateApplied: const Value(1),
      ),
    );
    await phone.forgetSync();
    final other = await Device.create(cloud);
    addTearDown(other.close);

    for (final device in [phone, other]) {
      expect((await device.sync.syncNow()).isComplete, isTrue);
      final transfer = await device.transaction('transfer');
      expect(transfer.valueInDestiny, 5);
      expect(transfer.exchangeRateApplied, 1);
    }
  });

  group('in the app itself', () {
    useAppDatabase();

    late Device phone;

    setUp(() async {
      FlutterSecureStorage.setMockInitialValues({});
      phone = await Device.main(cloud);
    });

    Future<void> uploadCredentials() async {
      Future<String> encrypt(String value) =>
          FirebaseCredentialsCipher.instance.encryptForUser(value, 'me');

      cloud
        ..put('credentials', 'all', {
          'binanceApiKey': await encrypt('fake-key'),
          'binanceSecret': await encrypt('fake-secret'),
          'nexusApiKey': await encrypt('fake-nexus'),
          'hiddenModePinHash': await encrypt('fake-hash'),
          'hiddenModePinSalt': await encrypt('fake-salt'),
        })
        ..put('userSettings', 'all', {
          'values': {'hiddenModeEnabled': '1'},
        });
    }

    test('the secrets come back once, and leave the cloud', () async {
      await uploadCredentials();
      expect((await phone.sync.syncNow()).isComplete, isTrue);

      expect(await BinanceCredentialsStore.instance.hasCredentials(), isTrue);
      final nexus = await AiCredentialsStore.instance.loadCredentials(
        AiProviderType.nexus,
      );
      expect(nexus!.apiKey, 'fake-nexus');
      expect(await HiddenModeService.instance.hasPin(), isTrue);
      expect(appStateSettings[SettingKey.hiddenModeEnabled], '1');
      expect(cloud.ids('credentials'), isEmpty);

      await phone.sync.uploadEverything();
      expect(cloud.ids('credentials'), isEmpty);
    });

    test('the secrets that the user deleted do not come back', () async {
      await uploadCredentials();
      await phone.forgetSync();
      await phone.sync.syncNow();

      expect(await BinanceCredentialsStore.instance.hasCredentials(), isFalse);
      expect(cloud.ids('credentials'), isEmpty);
    });

    test('the settings of the cloud are used at once', () async {
      cloud.put('userSettings', 'preferredCurrency', {
        'id': 'preferredCurrency',
        'device': 'x',
        'settingKey': 'preferredCurrency',
        'settingValue': 'EUR',
      });
      await phone.sync.syncNow();
      expect(appStateSettings[SettingKey.preferredCurrency], 'EUR');
    });

    test(
      'a new installation has nothing to upload before signing in',
      () async {
        expect(await phone.pending(), 0);
      },
    );

    test('everything can be deleted from the cloud', () async {
      await uploadCredentials();
      await phone.addAccount('account');
      await phone.addTransaction('t', -1, 'account');
      await phone.sync.syncNow();

      final result = await phone.sync.deleteCloudData();
      expect(result.status, SyncStatus.done);
      for (final collection in [
        'accounts',
        'transactions',
        'categories',
        'userSettings',
        'credentials',
      ]) {
        expect(await cloud.read(collection), isEmpty, reason: collection);
      }

      expect(await phone.transactions(), {'t': -1});
      expect(await phone.sync.ownerUid, isNull);
      expect((await phone.sync.syncNow()).status, SyncStatus.disabled);

      // And it can be turned on again
      await phone.sync.claimOwnership();
      await UserSettingService.instance.setItem(
        SettingKey.firebaseSyncEnabled,
        '1',
      );
      expect((await phone.sync.syncNow()).status, SyncStatus.done);
      expect(cloud.ids('transactions'), {'t'});
    });

    test('the photo of the user', () async {
      Future<List<int>?> photoOf(Device device) async {
        final service = AttachmentsService.forTesting(device.db);
        final photo = await service.firstByOwner(
          ownerType: AttachmentOwnerType.userProfile,
          ownerId: 'current',
          role: 'avatar',
        );
        return photo == null
            ? null
            : (await service.resolveFile(photo)).readAsBytes();
      }

      Future<void> setPhoto(List<int> bytes) async {
        final folder = await Directory.systemTemp.createTemp();
        addTearDown(() => folder.delete(recursive: true));
        final file = File('${folder.path}/photo.png');
        await file.writeAsBytes(bytes);

        final service = AttachmentsService.forTesting(phone.db);
        await service.deleteByOwner(
          ownerType: AttachmentOwnerType.userProfile,
          ownerId: 'current',
        );
        await service.attach(
          ownerType: AttachmentOwnerType.userProfile,
          ownerId: 'current',
          sourceFile: file,
          role: 'avatar',
        );
      }

      final other = await Device.create(cloud);
      addTearDown(other.close);

      for (final bytes in [
        img.encodePng(img.Image(width: 3, height: 3)),
        img.encodePng(img.Image(width: 5, height: 5)),
      ]) {
        await setPhoto(bytes);
        await phone.sync.syncNow();
        await other.sync.syncNow();
        expect(await photoOf(other), isNotEmpty);
        expect(await photoOf(other), await photoOf(phone));
      }

      cloud.documentsWritten = 0;
      await other.sync.uploadEverything();
      await phone.sync.uploadEverything();
      expect(cloud.documentsWritten, 0);

      await AttachmentsService.forTesting(phone.db).deleteByOwner(
        ownerType: AttachmentOwnerType.userProfile,
        ownerId: 'current',
      );
      await phone.sync.syncNow();
      await other.sync.syncNow();
      expect(await photoOf(other), isNull);
    });

    test('the changes go up by themselves', () async {
      await phone.sync.syncNow();
      phone.sync.start();
      await Future<void>.delayed(const Duration(milliseconds: 500));

      // With the services that the screens use
      await TagService.instance.insertTag(
        const TagInDB(id: 'tag', name: 'tag', color: 'ff0000', displayOrder: 0),
      );
      await Future<void>.delayed(const Duration(seconds: 4));
      expect(cloud.ids('tags'), {'tag'});

      await TagService.instance.deleteTag('tag');
      await Future<void>.delayed(const Duration(seconds: 4));
      expect(cloud.ids('tags'), isEmpty);
      expect(await phone.pending(), 0);
    });

    test('it is offline: nothing is deleted from the cloud', () async {
      await phone.addAccount('account');
      await phone.sync.syncNow();
      cloud.isOffline = true;
      expect((await phone.sync.deleteCloudData()).status, SyncStatus.offline);
    });
  });
}
