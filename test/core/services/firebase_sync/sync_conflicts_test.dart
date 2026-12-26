import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/date-utils/periodicity.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/services/auto_import/binance/binance_credentials_store.dart';
import 'package:nitido/core/services/firebase_credentials_cipher.dart';
import 'package:nitido/core/services/firebase_sync/sync_store.dart';
import 'package:nitido/core/services/firebase_sync_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/app_database.dart';
import '../../../support/memory_cloud.dart';

/// Situations in which something of the user could be lost.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late MemoryCloud cloud;

  Future<Device> newDevice({bool isOwner = true}) async {
    final device = await Device.create(cloud, isOwner: isOwner);
    addTearDown(device.close);
    return device;
  }

  Future<void> syncAll(List<Device> devices) async {
    for (final device in devices) {
      final result = await device.sync.syncNow();
      expect(result.status, SyncStatus.done, reason: '$result');
    }
  }

  Future<List<String>> tagsOf(Device device) async => [
    for (final row in await device.db.select(device.db.transactionTags).get())
      '${row.transactionID} ${row.tagID}',
  ];

  Future<Map<String, String>> categoriesOf(Device device) async => {
    for (final row in await device.db.select(device.db.categories).get())
      row.id: row.name,
  };

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    cloud = MemoryCloud();
  });

  Map<String, dynamic> legacyTransaction(
    String id,
    double value, {
    String category = 'C19',
    String? notes,
    bool isRecurrent = false,
  }) => {
    'id': id,
    'date': DateTime(2026, 1, 2, 3, 4).toIso8601String(),
    'accountID': 'account',
    'receivingAccountID': null,
    'value': value,
    'valueInDestiny': null,
    'title': null,
    'notes': notes,
    'type': 'expense',
    'status': null,
    'categoryID': category,
    'isHidden': false,
    'exchangeRateApplied': null,
    'exchangeRateSource': null,
    'intervalEach': isRecurrent ? 1 : null,
    'intervalPeriod': isRecurrent ? 'month' : null,
    'endDate': null,
    'remainingTransactions': null,
  };

  group('a category deleted in another phone', () {
    late Device a, b;

    setUp(() async {
      a = await newDevice();
      b = await newDevice();
      await a.addAccount('account');
      await a.addCategory('old');
      await a.addTransaction('t', -500, 'account', category: 'old');
      await syncAll([a, b]);
    });

    test('does not take the transactions that were moved meanwhile', () async {
      cloud.beforeRead = (collection) async {
        if (collection != 'categories') return;
        cloud.beforeRead = null;

        await a.db.customStatement("UPDATE transactions SET categoryID='C19'");
        await a.delete(a.db.categories, 'old');
        a.sync.didChangeAppLifecycleState(AppLifecycleState.paused);
        await Future<void>.delayed(const Duration(milliseconds: 300));
        expect(cloud['categories/old']!['deleted'], true);
      };
      await syncAll([b, b, a]);

      expect(await b.transactions(), {'t': -500});
      expect(await a.transactions(), {'t': -500});
      expect(cloud.ids('transactions'), {'t'});
    });

    test('does not take the ones moved to one that is missing', () async {
      await a.addCategory('new');
      await a.db.customStatement("UPDATE transactions SET categoryID='new'");
      await a.delete(a.db.categories, 'old');
      cloud.rejects = (doc) => doc.id == 'new';
      expect((await a.sync.syncNow()).rejected, 1);
      await syncAll([b]);
      expect((await b.transaction('t')).categoryID, 'C19');

      cloud.rejects = (_) => false;
      await syncAll([a, b, a]);
      expect((await b.transaction('t')).categoryID, 'new');
      expect((await a.transaction('t')).categoryID, 'new');
    });

    test('does not take the ones that the other did not know', () async {
      await b.addCategory('child', parent: 'old');
      await b.addTransaction('of b', -5, 'account', category: 'child');
      await b.sync.syncNow();
      await a.delete(a.db.categories, 'old');
      await syncAll([a, b, a]);

      for (final device in [a, b]) {
        expect(await device.transactions(), {'of b': -5});
        expect((await device.transaction('of b')).categoryID, 'C19');
      }
    });
  });

  test('moved to an account that is not in the cloud', () async {
    final a = await newDevice();
    final b = await newDevice();
    await a.addAccount('old');
    await a.addTransaction('t', -500, 'old');
    await a.addTag('tag');
    await a.db.customStatement(
      "INSERT INTO transactionTags VALUES ('t', 'tag')",
    );
    await syncAll([a, b]);

    await a.addAccount('new');
    await a.db.customStatement("UPDATE transactions SET accountID = 'new'");
    await a.delete(a.db.accounts, 'old');
    cloud.rejects = (doc) => doc.id == 'new';
    await a.sync.syncNow();
    expect((await b.sync.syncNow()).skipped, greaterThan(0));
    expect(cloud.ids('transactions'), {'t'});

    cloud.rejects = (_) => false;
    await syncAll([a, b, a]);
    for (final device in [a, b]) {
      expect((await device.transaction('t')).accountID, 'new');
      expect(await tagsOf(device), ['t tag']);
    }
  });

  group('something new in an account deleted in another phone', () {
    late Device a, b;

    setUp(() async {
      a = await newDevice();
      b = await newDevice();
      await a.addAccount('account');
      await syncAll([a, b]);
    });

    Future<void> expectKept() async {
      await syncAll([b, a, b]);
      for (final device in [a, b]) {
        expect(await device.transactions(), {'new': -5});
        expect(await device.accounts(), {'account': 'account USD'});
      }
    }

    test('written without connection, and uploaded later', () async {
      await a.delete(a.db.accounts, 'account');
      await a.sync.syncNow();

      cloud.isOffline = true;
      expect((await b.sync.syncNow()).status, SyncStatus.offline);
      await b.addTransaction('new', -5, 'account');
      cloud.isOffline = false;
      b.sync.didChangeAppLifecycleState(AppLifecycleState.paused);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(await b.pending(), 0);

      await expectKept();
    });

    test('uploaded before knowing it', () async {
      await a.delete(a.db.accounts, 'account');
      await a.sync.syncNow();

      // It has just downloaded, so it does not do it again
      await b.addTransaction('new', -5, 'account');
      cloud.documentsRead = 0;
      b.sync.didChangeAppLifecycleState(AppLifecycleState.paused);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(cloud.documentsRead, 0);
      expect(cloud.ids('transactions'), {'new'});

      await expectKept();
    });
  });

  group('the first synchronization after updating', () {
    late Device phone;

    setUp(() async {
      phone = await newDevice();
      await phone.addAccount('account');
    });

    test('takes what the old version could not download', () async {
      await phone.addTransaction(
        'rent',
        -300,
        'account',
        change: (e) => e.copyWith(
          intervalPeriod: const Value(Periodicity.month),
          intervalEach: const Value(1),
        ),
      );
      await phone.addTransaction(
        'note',
        -1,
        'account',
        change: (e) => e.copyWith(notes: const Value('wrong')),
      );
      cloud
        ..put(
          'transactions',
          'rent',
          legacyTransaction('rent', -400, isRecurrent: true),
        )
        ..put('transactions', 'note', legacyTransaction('note', -1));
      await phone.forgetSync();
      await phone.sync.syncNow();

      expect(await phone.transactions(), {'rent': -400, 'note': -1});
      expect((await phone.transaction('note')).notes, isNull);
      expect(cloud['transactions/rent']!['value'], -400);
      expect(cloud['transactions/note']!['notes'], isNull);
    });

    test('keeps what the old version did not upload', () async {
      await phone.addAccount('binance', name: 'Binance', iniValue: 800);
      await phone.addTransaction(
        't',
        -1,
        'account',
        change: (e) =>
            e.copyWith(status: const Value(TransactionStatus.reconciled)),
      );
      final account = <String, dynamic>{
        'id': 'binance',
        'name': 'Binance',
        'iniValue': 0,
        'date': '2020-01-01T00:00:00.000',
        'type': 'normal',
        'iconId': 'icon',
        'displayOrder': 0,
        'currencyId': 'USD',
      };
      cloud
        ..put('accounts', 'binance', account)
        ..put('transactions', 't', legacyTransaction('t', -2));
      await phone.forgetSync();
      await phone.sync.syncNow();

      expect(cloud['accounts/binance']!['iniValue'], 800);
      expect(cloud['transactions/t'], containsPair('status', 'reconciled'));
      expect(cloud['transactions/t'], containsPair('value', -2));
      expect(
        (await phone.transaction('t')).status,
        TransactionStatus.reconciled,
      );
    });

    test('does not bring back what a phone with this one deleted', () async {
      await phone.addTransaction('t', -1, 'account');
      cloud.put('transactions', 't', {
        'id': 't',
        'deleted': true,
        'device': 'x',
      });
      await phone.forgetSync();
      await phone.sync.syncNow();
      expect(await phone.transactions(), isEmpty);
      expect(cloud.ids('transactions'), isEmpty);
    });

    test('does not bring back the ones of a deleted category', () async {
      cloud.put(
        'transactions',
        'deleted',
        legacyTransaction('deleted', -300, category: 'gone'),
      );
      await phone.forgetSync();

      for (var i = 0; i < 2; i++) {
        expect((await phone.sync.syncNow()).skipped, 1);
        expect(await phone.transactions(), isEmpty);
      }

      // Unless the user asks for everything
      expect((await phone.sync.downloadEverything()).skipped, 0);
      expect(await phone.transactions(), {'deleted': -300});
      expect((await phone.transaction('deleted')).categoryID, 'C19');
    });

    test('in a new phone they get another category', () async {
      await phone.sync.syncNow();
      cloud.put(
        'transactions',
        'unknown',
        legacyTransaction('unknown', -300, category: 'gone'),
      );
      final other = await newDevice();
      await other.sync.syncNow();
      expect(await other.transactions(), {'unknown': -300});
    });
  });

  group('the account that the old version invented', () {
    Future<void> addPlaceholder(Device device, String id) => device.db
        .into(device.db.accounts)
        .insert(
          AccountInDB(
            id: id,
            name: 'Cuenta Recuperada',
            iniValue: 0,
            date: DateTime(2026),
            type: AccountType.normal,
            iconId: 'help_outline',
            displayOrder: 999,
            currencyId: 'USD',
          ),
        );

    late Device a, b;

    setUp(() async {
      a = await newDevice();
      b = await newDevice();
      await a.addAccount('bdv', name: 'Bank', currency: 'VES', iniValue: 90000);
      await a.addTransaction('t', -50000, 'bdv');
      await addPlaceholder(b, 'bdv');
      await b.addTransaction('t', -50000, 'bdv');
    });

    for (final wasUsed in [true, false]) {
      test('gives way to the real one (used: $wasUsed)', () async {
        if (wasUsed) {
          await a.forgetSync();
          await b.forgetSync();
        }
        await syncAll([b]);
        expect(cloud.ids('accounts'), isEmpty);
        expect(await b.pending(), 0);

        await syncAll([a, b, a]);
        for (final device in [a, b]) {
          expect(await device.accounts(), {'bdv': 'Bank VES'});
          expect(await device.transactions(), {'t': -50000});
        }
        expect(cloud['accounts/bdv']!['iniValue'], 90000);
      });
    }

    test('does not win if the old version uploaded it', () async {
      await a.forgetSync();
      cloud.put('accounts', 'bdv', {
        'id': 'bdv',
        'name': 'Cuenta Recuperada',
        'iniValue': 0,
        'date': '2026-01-01T00:00:00.000',
        'type': 'normal',
        'iconId': 'help_outline',
        'displayOrder': 999,
        'currencyId': 'USD',
      });
      await syncAll([a]);
      expect(await a.accounts(), {'bdv': 'Bank VES'});
      expect(cloud['accounts/bdv']!['currencyId'], 'VES');

      // Not even when it is the only thing that the cloud has
      final other = await newDevice();
      cloud.put('accounts', 'only', {
        ...cloud['accounts/bdv']!,
        'id': 'only',
        'name': 'Cuenta Recuperada',
        'iconId': 'help_outline',
        'currencyId': 'USD',
        'iniValue': 0,
      });
      await syncAll([other]);
      expect(await other.accounts(), {'bdv': 'Bank VES'});
    });

    test('does not delete the real one when replacing the cloud', () async {
      await syncAll([a]);
      expect((await b.sync.replaceCloudWithLocal()).status, SyncStatus.done);
      expect(cloud['accounts/bdv']!['currencyId'], 'VES');
    });

    test('is a normal one if the user changes it', () async {
      await b.db.customStatement("UPDATE accounts SET name = 'Mine'");
      await syncAll([b]);
      expect(cloud['accounts/bdv']!['name'], 'Mine');
    });
  });

  test('the onboarding does not win over what was in the cloud', () async {
    final a = await newDevice();
    await a.addCategory('pve_e01', name: 'My food');
    await a.addCategory('pve_e02', name: 'Taxi');
    await a.db.customStatement(
      "INSERT INTO userSettings VALUES ('dashboardLayout', 'mine')",
    );
    await a.sync.syncNow();
    await a.delete(a.db.categories, 'pve_e02');
    await a.sync.syncNow();

    final phone = await newDevice();
    cloud.isOffline = true;
    expect((await phone.sync.syncNow()).status, SyncStatus.offline);
    await phone.addCategory('pve_e01', name: 'Food');
    await phone.addCategory('pve_e02', name: 'Taxi');
    await phone.addCategory('pve_e03', name: 'Only here');
    await phone.addAccount('account');
    await phone.db.customStatement(
      "INSERT INTO userSettings VALUES ('dashboardLayout', 'default')",
    );
    cloud.isOffline = false;
    await syncAll([phone, a]);

    expect(cloud['userSettings/dashboardLayout']!['settingValue'], 'mine');
    for (final device in [phone, a]) {
      final categories = await categoriesOf(device);
      expect(categories['pve_e01'], 'My food');
      expect(categories, isNot(contains('pve_e02')));
      expect(categories['pve_e03'], 'Only here');
      expect((await device.accounts()).keys, ['account']);
    }
  });

  for (final isKnown in [true, false]) {
    test('remove a tag that has another id here (known: $isKnown)', () async {
      final a = await newDevice();
      final b = await newDevice();
      await a.addAccount('account');
      await a.addTransaction('t', -5, 'account');
      await a.addTag('ta', name: 'food');
      await a.db.customStatement(
        "INSERT INTO transactionTags VALUES ('t', 'ta')",
      );
      await b.addTag('tb', name: 'food');
      await syncAll([a, b, if (isKnown) a]);
      expect(await tagsOf(b), ['t tb']);

      await b.db.customStatement('DELETE FROM transactionTags');
      await syncAll([b, a]);
      expect(await tagsOf(a), isEmpty);

      final c = await newDevice();
      await syncAll([c]);
      expect(await tagsOf(c), isEmpty);

      // And it can be added again
      await a.db.customStatement(
        "INSERT INTO transactionTags VALUES ('t', 'ta')",
      );
      await syncAll([a, b]);
      expect(await tagsOf(b), ['t tb']);
      await b.sync.downloadEverything();
      expect(await tagsOf(b), ['t tb']);
    });
  }

  test('a tag removed only with the id of the other phone', () async {
    final a = await newDevice();
    final b = await newDevice();
    await a.addAccount('account');
    await a.addTransaction('t', -5, 'account');
    await a.addTag('ta', name: 'food');
    await a.db.customStatement(
      "INSERT INTO transactionTags VALUES ('t', 'ta')",
    );
    await b.addTag('tb', name: 'food');
    await syncAll([a, b, a]);

    cloud.clock += const Duration(minutes: 1).inMicroseconds;
    cloud.put('transactionTags', 't_tb', {
      'id': 't_tb',
      'deleted': true,
      'device': 'x',
    });
    await syncAll([a]);
    expect(await tagsOf(a), isEmpty);
    expect(cloud.ids('transactionTags'), isEmpty);
  });

  group('a name that is used again', () {
    test('is not the category that had it before', () async {
      final a = await newDevice();
      final b = await newDevice();
      await a.addAccount('account');
      await a.addCategory('c1', name: 'Food');
      await syncAll([a, b]);

      await a.db.customStatement(
        "UPDATE categories SET name = 'Old food' WHERE id = 'c1'",
      );
      await a.sync.syncNow();
      await a.addCategory('c2', name: 'Food');
      await a.addTransaction('t', -5, 'account', category: 'c2');
      await a.sync.syncNow();
      // Now the one with the old name is the last one
      await a.db.customStatement(
        "UPDATE categories SET color = '00ff00' WHERE id = 'c1'",
      );
      await syncAll([a, b]);

      expect((await b.transaction('t')).categoryID, 'c2');
      final categories = await categoriesOf(b);
      expect([categories['c1'], categories['c2']], ['Old food', 'Food']);
    });

    test('is not a default category of a new phone', () async {
      final a = await newDevice();
      await a.addAccount('account');
      await a.db.customStatement(
        "UPDATE categories SET name = 'Mine' WHERE id = 'C19'",
      );
      await a.addCategory('1a2b', name: 'Expenses');
      await a.addTransaction('t', -5, 'account', category: '1a2b');
      await a.sync.syncNow();

      final b = await newDevice();
      await syncAll([b]);
      expect((await b.transaction('t')).categoryID, '1a2b');
      final categories = await categoriesOf(b);
      expect([categories['C19'], categories['1a2b']], ['Mine', 'Expenses']);
    });

    test('can be exchanged between two accounts', () async {
      final a = await newDevice();
      final b = await newDevice();
      await a.addAccount('x', name: 'X');
      await a.addAccount('y', name: 'Y');
      await syncAll([a, b]);
      for (final (id, name) in [('x', 'Z'), ('y', 'X'), ('x', 'Y')]) {
        await a.db.customStatement(
          'UPDATE accounts SET name = ? WHERE id = ?',
          [name, id],
        );
      }
      await syncAll([a, b]);
      expect(await b.accounts(), {'x': 'Y USD', 'y': 'X USD'});
    });

    test('comes back if the new one can not be saved', () async {
      final a = await newDevice();
      await a.addAccount('x', name: 'X');
      await a.sync.syncNow();
      cloud.clock += const Duration(minutes: 1).inMicroseconds;
      cloud.put('accounts', 'x', {
        ...cloud['accounts/x']!,
        'name': 'Other',
        'currencyId': 'unknown',
      });
      expect((await a.sync.syncNow()).skipped, 1);
      expect(await a.accounts(), {'x': 'X USD'});
    });
  });

  test('only what is wrong of a big group is skipped', () async {
    final a = await newDevice();
    await a.addAccount('account');
    for (var i = 0; i < 600; i++) {
      await a.addTransaction('$i', -1, 'account');
    }
    await a.sync.syncNow();
    cloud.put('transactions', '10', {
      ...cloud['transactions/10']!,
      // Against a CHECK of the table
      'intervalPeriod': 'month',
    });

    final phone = await newDevice();
    final result = await phone.sync.syncNow();
    expect(result.skipped, 1);
    expect(await phone.transactions(), hasLength(599));

    cloud.clock += const Duration(minutes: 1).inMicroseconds;
    cloud.put('transactions', '10', {
      ...cloud['transactions/10']!,
      'intervalPeriod': null,
    });
    await syncAll([phone]);
    expect(await phone.transactions(), hasLength(600));
  });

  group('a restored backup', () {
    const tables = ['appData', 'accounts', 'transactions', 'syncPending'];
    late Device device;
    late List<List<QueryRow>> backup;

    Future<void> restore() => device.db.transaction(() async {
      final db = device.db;
      Future<void> insert(String table, List<QueryRow> rows) async {
        for (final row in rows) {
          await db.customStatement(
            'INSERT INTO $table '
            'VALUES (${row.data.values.map((_) => '?').join(', ')})',
            row.data.values.toList(),
          );
        }
      }

      await db.customStatement(
        "INSERT OR REPLACE INTO appData VALUES ('syncApplying', '1')",
      );
      for (final table in tables.skip(1).toList().reversed) {
        await db.customStatement('DELETE FROM $table');
      }
      for (var i = 1; i < tables.length; i++) {
        await insert(tables[i], backup[i]);
      }
      await db.customStatement('DELETE FROM appData');
      await insert('appData', backup[0]);
    });

    setUp(() async {
      device = await newDevice();
      await device.addAccount('account');
      await device.addTransaction('keep', -1, 'account');
      await device.addTransaction('lost', -2, 'account');
      await device.sync.syncNow();
      backup = [
        for (final table in tables)
          await device.db.customSelect('SELECT * FROM $table').get(),
      ];
      // By mistake
      await device.delete(device.db.transactions, 'lost');
      await device.sync.syncNow();
    });

    test('is not uploaded until the user chooses', () async {
      await restore();
      expect(
        (await device.sync.uploadEverything()).status,
        SyncStatus.restoredBackup,
      );
      expect(cloud.ids('transactions'), {'keep'});
    });

    final operations = <String, Future<SyncResult> Function(Device)>{
      'replace': (device) => device.sync.replaceCloudWithLocal(),
      'download': (device) => device.sync.downloadEverything(),
    };
    for (final MapEntry(key: name, value: operation) in operations.entries) {
      test('is still noticed if the $name fails', () async {
        await restore();
        cloud.isOffline = true;
        expect((await operation(device)).status, SyncStatus.offline);
        cloud.isOffline = false;

        expect((await device.sync.syncNow()).status, SyncStatus.restoredBackup);
        expect(await device.transactions(), {'keep': -1, 'lost': -2});

        expect((await operation(device)).status, SyncStatus.done);
        expect((await device.sync.syncNow()).status, SyncStatus.done);
        expect(await device.transactions(), {
          'keep': -1,
          if (name != 'download') 'lost': -2,
        });
      });
    }

    test('is noticed in the middle of a synchronization', () async {
      cloud.beforeRead = (_) async {
        cloud.beforeRead = null;
        await restore();
      };
      expect((await device.sync.syncNow()).status, SyncStatus.restoredBackup);
      expect((await device.sync.syncNow()).status, SyncStatus.restoredBackup);
      expect(await device.transactions(), {'keep': -1, 'lost': -2});
    });
  });

  group('the database of an old version', () {
    test('has an owner even if Firebase fails the first time', () async {
      final phone = await newDevice();
      await phone.addAccount('account');
      await phone.forgetSync();
      await SyncStore(
        phone.db,
      ).save(AppDataKey.syncOwner, SyncStore.unknownOwner);

      phone
        ..isFirebaseAvailable = false
        ..uid = null;
      expect((await phone.sync.syncNow()).status, SyncStatus.signedOut);

      phone
        ..isFirebaseAvailable = true
        ..uid = 'me';
      expect((await phone.sync.syncNow()).status, SyncStatus.done);
      expect(cloud.ids('accounts'), {'account'});
    });

    group('in the app itself', () {
      useAppDatabase();

      late Device phone;

      setUp(() async {
        FlutterSecureStorage.setMockInitialValues({});
        phone = await Device.main(cloud);
      });

      test('gets the keys of an account that it had never used', () async {
        Future<String> encrypt(String value) =>
            FirebaseCredentialsCipher.instance.encryptForUser(value, 'me');
        cloud.put('credentials', 'all', {
          'binanceApiKey': await encrypt('fake-key'),
          'binanceSecret': await encrypt('fake-secret'),
        });

        // It saved this in every start, even without a session
        final store = SyncStore(phone.db);
        await store.reset();
        await store.save(AppDataKey.lastPullAt, '1');
        await phone.sync.claimOwnership();
        await phone.sync.syncNow();
        expect(await BinanceCredentialsStore.instance.hasCredentials(), isTrue);
        expect(cloud.ids('credentials'), isEmpty);
      });

      for (final isCut in [true, false]) {
        test('goes on if the cloud is not deleted (cut: $isCut)', () async {
          await phone.addAccount('account');
          await phone.addTransaction('t', -1, 'account');
          await phone.sync.syncNow();

          cloud.isOffline = !isCut;
          cloud.beforeRead = (collection) async {
            if (collection == 'transactions') cloud.isOffline = true;
          };
          expect(
            (await phone.sync.deleteCloudData()).status,
            SyncStatus.offline,
          );
          cloud
            ..beforeRead = null
            ..isOffline = false;
          expect(cloud.ids('accounts'), isCut ? isEmpty : {'account'});

          await phone.addAccount('later');
          expect((await phone.sync.syncNow()).status, SyncStatus.done);
          expect(cloud.ids('accounts'), {'account', 'later'});
        });
      }
    });
  });
}
