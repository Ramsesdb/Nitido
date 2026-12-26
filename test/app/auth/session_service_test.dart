import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_secure_storage/test/test_flutter_secure_storage_platform.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/auth/session_service.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/services/attachments/attachment_model.dart';
import 'package:nitido/core/services/attachments/attachments_service.dart';
import 'package:nitido/core/services/auto_import/binance/binance_credentials_store.dart';
import 'package:nitido/core/services/firebase_sync/sync_store.dart';
import 'package:nitido/core/services/firebase_sync_service.dart';

import '../../auto_import/support/fake_listener.dart';
import '../../support/app_database.dart';
import '../../support/fake_account.dart';
import '../../support/memory_cloud.dart';

void main() {
  useAppDatabase();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late MemoryCloud cloud;
  late MemoryCloud otherCloud;
  late Device device;
  late FakeAccount account;
  late SessionService session;

  /// The device was never used with an account.
  setUp(() async {
    FakeListener();
    FlutterSecureStorage.setMockInitialValues({});
    await db.delete(db.pendingImports).go();
    await db.delete(db.tags).go();
    await UserSettingService.instance.initializeGlobalStateMap();
    await AppDataService.instance.initializeGlobalStateMap();
    for (final key in [AppDataKey.onboarded, AppDataKey.introSeen]) {
      await AppDataService.instance.setItem(key, null);
    }

    cloud = MemoryCloud();
    otherCloud = MemoryCloud();
    device = await Device.main(cloud);
    await SyncStore(db).reset();
    device
      ..clouds['other'] = otherCloud
      ..uid = null;
    account = FakeAccount(device);
    session = SessionService.forTesting(account, sync: device.sync);
  });

  tearDown(() => device.sync.stop());

  var questions = <String>[];
  setUp(() => questions = []);

  Future<SignInResult> signIn({
    bool replaces = false,
    LocalDataChoice? choice,
  }) => session.signIn(
    confirmReplacing: () async {
      questions.add('replace');
      return replaces;
    },
    chooseData: ({required isCloudEmpty}) async {
      questions.add(isCloudEmpty ? 'upload' : 'choose');
      return choice;
    },
  );

  /// Another phone of [uid] with an account and a transaction.
  Future<void> fillCloud(MemoryCloud cloud, {String uid = 'me'}) async {
    final phone = await Device.create(cloud, uid: uid);
    addTearDown(phone.close);
    await phone.addAccount('cloud');
    await phone.addTransaction('in cloud', -5, 'cloud');
    expect((await phone.sync.syncNow()).isComplete, isTrue);
  }

  /// A movement captured from the bank, that only exists in this device.
  Future<void> addPendingImport() => db.customStatement(
    'INSERT INTO pendingImports '
    '(id, amount, currencyId, date, type, rawText, channel) VALUES '
    "('p', 10, 'VES', '2026-01-01', 'E', 'message of the bank', 'sms')",
  );

  void expectNoSession() {
    expect(device.uid, isNull);
    expect(appStateData[AppDataKey.onboarded], isNot('1'));
  }

  group('signing in', () {
    test('someone new', () async {
      expect(await signIn(), SignInResult.newUser);

      expect(questions, isEmpty);
      expect(await device.sync.ownerUid, 'me');
      expect(appStateData[AppDataKey.onboarded], '1');
      expect(appStateSettings[SettingKey.userName], "Ana O'Neil");
    });

    test('someone with data in the cloud', () async {
      await fillCloud(cloud);

      expect(await signIn(), SignInResult.returningUser);
      expect(await device.transactions(), {'in cloud': -5});
    });

    test('with an unreachable cloud is not taken as new', () async {
      await fillCloud(cloud);
      cloud.isOffline = true;

      expect(await signIn(), SignInResult.offline);
      expectNoSession();
      expect(await device.sync.ownerUid, isNull);

      cloud.isOffline = false;
      expect(await signIn(), SignInResult.returningUser);
    });

    test('with a download that is cut is not taken as new', () async {
      await fillCloud(cloud);
      var reads = 0;
      cloud.beforeRead = (_) async {
        if (reads++ > 3) throw StateError('broken');
      };

      expect(await signIn(), SignInResult.failed);
      expectNoSession();
      expect(await device.accounts(), isEmpty);
    });

    test('that is cancelled does not change anything', () async {
      account.chosen = null;
      await addAccount('mine');

      expect(await signIn(), SignInResult.cancelled);
      expectNoSession();
      expect((await device.accounts()).keys, ['mine']);
    });

    test('asks before uploading what was written without an account', () async {
      await addAccount('mine');

      expect(await signIn(), SignInResult.cancelled);
      expect(questions, ['upload']);
      expectNoSession();
      expect(cloud.ids('accounts'), isEmpty);

      expect(
        await signIn(choice: LocalDataChoice.keep),
        SignInResult.returningUser,
      );
      expect(cloud.ids('accounts'), {'mine'});
    });

    test('can discard what was written without an account', () async {
      await addAccount('mine');

      expect(
        await signIn(choice: LocalDataChoice.discard),
        SignInResult.newUser,
      );
      expect(await device.accounts(), isEmpty);
      expect(cloud.ids('accounts'), isEmpty);
    });

    test('asks about the data of a session closed before updating', () async {
      await addAccount('mine');
      await SyncStore(db).save(AppDataKey.syncOwner, SyncStore.unknownOwner);

      expect(await signIn(), SignInResult.cancelled);
      expect(questions, ['upload']);
      expect(cloud.ids('accounts'), isEmpty);
    });

    test('does not repeat the onboarding if the app is closed', () async {
      await fillCloud(cloud);
      await signIn();

      // What the app reads when it starts again
      await AppDataService.instance.initializeGlobalStateMap();
      expect(appStateData[AppDataKey.onboarded], '1');
      expect(appStateData[AppDataKey.introSeen], '1');
      expect(session.isFirstTime, isTrue);
    });

    test('someone new still has to see the onboarding', () async {
      await signIn();
      await AppDataService.instance.initializeGlobalStateMap();
      expect(appStateData[AppDataKey.introSeen], isNot('1'));
    });

    test('with data in both sides asks before mixing it', () async {
      await fillCloud(cloud);
      await addAccount('mine');

      expect(await signIn(), SignInResult.cancelled);
      expect(questions, ['choose']);
      expectNoSession();
      expect((await device.accounts()).keys, ['mine']);
      expect(cloud.ids('accounts'), {'cloud'});

      expect(
        await signIn(choice: LocalDataChoice.keep),
        SignInResult.returningUser,
      );
      expect((await device.accounts()).keys, {'mine', 'cloud'});
      expect(cloud.ids('accounts'), {'mine', 'cloud'});
    });

    test('with data in both sides can use the one of the cloud', () async {
      await fillCloud(cloud);
      await addAccount('mine');

      expect(
        await signIn(choice: LocalDataChoice.discard),
        SignInResult.returningUser,
      );
      expect((await device.accounts()).keys, {'cloud'});
      expect(cloud.ids('accounts'), {'cloud'});
    });

    test('again keeps the changes made in the meantime', () async {
      await signIn();
      await addAccount('mine');
      await session.signOut();
      expectNoSession();
      await addAccount('later');

      expect(await signIn(), SignInResult.returningUser);
      expect(questions, isEmpty);
      expect(cloud.ids('accounts'), {'mine', 'later'});
    });

    test('again works without connection if the data is here', () async {
      await signIn();
      await addAccount('mine');
      await session.signOut();
      cloud.isOffline = true;

      expect(await signIn(), SignInResult.returningUser);
      expect(device.uid, 'me');
    });

    test('again after restoring a backup asks what to do', () async {
      await signIn();
      await addAccount('mine');
      await device.sync.syncNow();
      final serial = await SyncStore(db).read(AppDataKey.syncSerial);
      await device.sync.syncNow();
      await addAccount('more');
      await device.sync.syncNow();
      await SyncStore(db).save(AppDataKey.syncSerial, serial);
      await session.signOut();

      expect(await signIn(), SignInResult.restoredBackup);
      expect(device.uid, 'me');
    });

    test('again after restoring an empty backup asks what to do', () async {
      await signIn();
      final serial = await SyncStore(db).read(AppDataKey.syncSerial);
      await addAccount('mine');
      await device.sync.syncNow();
      await SyncStore(db).withoutTracking(() => db.delete(db.accounts).go());
      await SyncStore(db).save(AppDataKey.syncSerial, serial);
      await session.signOut();

      expect(await signIn(), SignInResult.restoredBackup);
      expect(device.uid, 'me');
      expect(cloud.ids('accounts'), {'mine'});
    });

    test('joins a backup without an owner without asking twice', () async {
      await signIn();
      await addAccount('mine');
      await device.sync.syncNow();
      await session.signOut();
      // A backup made with a version that did not save the owner
      await SyncStore(db).reset();
      await SyncStore(db).save(AppDataKey.syncOwner, SyncStore.unknownOwner);
      await addAccount('old');

      expect(
        await signIn(choice: LocalDataChoice.keep),
        SignInResult.returningUser,
      );
      expect(questions, ['choose']);
      expect(cloud.ids('accounts'), {'mine', 'old'});
    });

    test('does not delete the author of the transactions', () async {
      await signIn();
      await addAccount('mine');
      await addTransaction('t', -1, account: 'mine');
      await db.customStatement("UPDATE transactions SET createdBy = 'me'");

      await session.signOut();
      await signIn();

      expect((await device.transaction('t')).createdBy, 'me');
      expect(await db.select(db.users).map((u) => u.email).get(), [
        'me@example.com',
      ]);
    });
  });

  group('another person', () {
    setUp(() async {
      await signIn();
      await addAccount('mine');
      await addTransaction('t', -1, account: 'mine');
      await BinanceCredentialsStore.instance.save(apiKey: 'k', apiSecret: 's');
      await device.sync.syncNow();
      await session.signOut();
      await fillCloud(otherCloud, uid: 'other');
      otherCloud.documentsWritten = 0;
      account.chosen = 'other';
    });

    test('can not enter without deleting the data', () async {
      expect(await signIn(), SignInResult.cancelled);
      expect(questions, ['replace']);
      expectNoSession();
      expect((await device.accounts()).keys, ['mine']);
      expect(otherCloud.documentsWritten, 0);
      expect(await device.sync.ownerUid, 'me');
    });

    test('starts clean, and never sees nor uploads it', () async {
      expect(await signIn(replaces: true), SignInResult.returningUser);

      expect((await device.accounts()).keys, ['cloud']);
      expect(await device.transactions(), {'in cloud': -5});
      expect(await BinanceCredentialsStore.instance.hasCredentials(), isFalse);

      await device.sync.uploadEverything();
      expect(otherCloud.ids('accounts'), {'cloud'});
      expect(cloud.ids('accounts'), {'mine'});
    });

    test('is not asked until the cloud can be reached', () async {
      otherCloud.isOffline = true;

      expect(await signIn(replaces: true), SignInResult.offline);
      expect(questions, isEmpty);
      expect((await device.accounts()).keys, ['mine']);
    });
  });

  group('another person, in a device without accounts,', () {
    setUp(() async {
      await signIn();
      await BinanceCredentialsStore.instance.save(apiKey: 'k', apiSecret: 's');
      await addPendingImport();
      await device.addTag('private tag');
      await session.signOut();
      await session.continueWithoutAccount();
      account.chosen = 'other';
    });

    Future<void> expectNothingLeft() async {
      expect(await BinanceCredentialsStore.instance.hasCredentials(), isFalse);
      expect(await db.select(db.pendingImports).get(), isEmpty);
      expect(await db.select(db.tags).get(), isEmpty);
      expect(otherCloud.ids('tags'), isEmpty);
    }

    test('does not receive what was left', () async {
      expect(await signIn(), SignInResult.cancelled);
      expect(questions, ['replace']);

      expect(await signIn(replaces: true), SignInResult.newUser);
      await expectNothingLeft();
    });

    test('is asked if nobody knows whose it is', () async {
      await SyncStore(db).reset();

      expect(await signIn(), SignInResult.cancelled);
      expect(questions, ['upload']);

      expect(
        await signIn(choice: LocalDataChoice.discard),
        SignInResult.newUser,
      );
      await expectNothingLeft();
    });
  });

  group('a deletion that could not be finished', () {
    late _SecureStorage storage;

    setUp(() async {
      final platform = FlutterSecureStoragePlatform.instance;
      addTearDown(() => FlutterSecureStoragePlatform.instance = platform);
      storage = _SecureStorage({'binance_api_key': 'k'});
      FlutterSecureStoragePlatform.instance = storage;

      await signIn();
      await addAccount('mine');
      await session.signOut();
      account.chosen = 'other';
      expect(await signIn(replaces: true), SignInResult.notDeleted);
      expectNoSession();
    });

    test('has to be finished before another person enters', () async {
      expect(await signIn(replaces: true), SignInResult.notDeleted);
      expectNoSession();

      storage.isBroken = false;
      expect(await signIn(), SignInResult.newUser);
      expect(storage.data, isEmpty);
    });

    test('is tried once more to continue without an account', () async {
      expect(await session.continueWithoutAccount(), isFalse);
      expect(appStateData[AppDataKey.onboarded], '1');

      // From now on the keys are of the new user
      storage
        ..isBroken = false
        ..data['binance_api_key'] = 'new';
      expect(await session.continueWithoutAccount(), isTrue);
      expect(storage.data, {'binance_api_key': 'new'});
    });
  });

  test('a backup of nobody knows who is not taken as of the user', () async {
    await signIn();
    await addAccount('mine');
    await device.sync.syncNow();
    await SyncStore(db).reset();
    await SyncStore(db).save(AppDataKey.syncOwner, SyncStore.unknownOwner);
    await addAccount('from backup');

    expect((await device.sync.syncNow()).status, SyncStatus.notOwner);
    expect(await device.sync.ownerUid, isNull);
    expect(cloud.ids('accounts'), {'mine'});
  });

  group('discarding a backup', () {
    setUp(() async {
      await fillCloud(cloud);
      await signIn();
      await SyncStore(db).reset();
      await addAccount('from backup');
    });

    test('leaves only what the cloud has', () async {
      await UserSettingService.instance.setItem(
        SettingKey.autoImportEnabled,
        '1',
      );
      final result = await session.replaceBackupWithCloud();

      expect(result.status, SyncStatus.done);
      expect((await device.accounts()).keys, ['cloud']);
      expect(cloud.ids('accounts'), {'cloud'});
      expect(await device.sync.ownerUid, 'me');
      expect(appStateData[AppDataKey.onboarded], '1');
      expect(appStateData[AppDataKey.introSeen], '1');
      expect(appStateSettings[SettingKey.autoImportEnabled], '1');
      await UserSettingService.instance.setItem(
        SettingKey.autoImportEnabled,
        '0',
      );
    });

    test('deletes its receipts, but not the ones of before', () async {
      final folder = await Directory.systemTemp.createTemp('receipts_');
      addTearDown(() => folder.delete(recursive: true));
      final source = File('${folder.path}/receipt.pdf')
        ..writeAsStringSync('receipt');

      Future<File> attach(String owner) async {
        await addAccount(owner);
        final attachment = await AttachmentsService.instance.attach(
          ownerType: AttachmentOwnerType.account,
          ownerId: owner,
          sourceFile: source,
        );
        return AttachmentsService.instance.resolveFile(attachment);
      }

      // The data that the phone had before restoring, and then the backup
      final before = await attach('before');
      final previous = File(await db.preRestoreBackupPath);
      if (previous.existsSync()) previous.deleteSync();
      await db.customStatement('VACUUM INTO ?', [previous.path]);
      addTearDown(previous.delete);
      await db.customStatement('DELETE FROM attachments');
      final ofBackup = await attach('of the backup');

      expect((await session.replaceBackupWithCloud()).status, SyncStatus.done);

      expect(ofBackup.existsSync(), isFalse);
      expect(before.existsSync(), isTrue);
    });

    test('keeps it if the cloud can not be reached', () async {
      cloud.isOffline = true;
      final result = await session.replaceBackupWithCloud();

      expect(result.status, SyncStatus.offline);
      expect((await device.accounts()).keys, {'cloud', 'from backup'});
    });

    test('keeps it if there is nothing in the cloud', () async {
      device.clouds['me'] = MemoryCloud();
      final result = await session.replaceBackupWithCloud();

      expect(result.isComplete, isFalse);
      expect((await device.accounts()).keys, {'cloud', 'from backup'});
    });
  });

  group('continuing without an account', () {
    test('closes the session that was left', () async {
      device.uid = 'me';
      await session.continueWithoutAccount();

      expect(device.uid, isNull);
      expect(appStateData[AppDataKey.onboarded], '1');
      expect(appStateData[AppDataKey.introSeen], isNot('1'));
    });

    test('goes straight to the data that is here', () async {
      await addAccount('mine');
      await session.continueWithoutAccount();
      expect(appStateData[AppDataKey.introSeen], '1');
    });

    test('forgets the account of an empty device', () async {
      await signIn();
      await session.signOut();
      await session.continueWithoutAccount();
      expect(await device.sync.ownerUid, isNull);
    });
  });

  group('deleting', () {
    setUp(() async {
      await signIn();
      await addAccount('mine');
      await addTransaction('t', -1, account: 'mine');
      await device.sync.syncNow();
    });

    test('the data of the device does not touch the cloud', () async {
      expect(await session.deleteData(), DeletionResult.done);
      expectNoSession();
      expect(await device.accounts(), isEmpty);
      expect(cloud.ids('transactions'), {'t'});

      expect(await signIn(), SignInResult.returningUser);
      expect(await device.transactions(), {'t': -1});
    });

    test('also the cloud', () async {
      expect(await session.deleteData(alsoCloud: true), DeletionResult.done);
      expectNoSession();
      expect(await device.accounts(), isEmpty);
      expect(cloud.ids('accounts'), isEmpty);

      expect(await signIn(), SignInResult.newUser);
      expect(await device.accounts(), isEmpty);
    });

    test('also the cloud, without connection, does nothing', () async {
      cloud.isOffline = true;
      expect(
        await session.deleteData(alsoCloud: true),
        DeletionResult.cloudFailed,
      );
      expect(device.uid, 'me');
      expect(await device.transactions(), {'t': -1});
    });

    test('says that the device could not be emptied', () async {
      await db.customStatement(
        'CREATE TRIGGER no_deletion BEFORE DELETE ON currencies '
        "BEGIN SELECT RAISE(ABORT, 'no'); END",
      );
      expect(await session.deleteData(), DeletionResult.deviceFailed);
      await db.customStatement('DROP TRIGGER no_deletion');

      expect(device.uid, 'me');
      expect(await device.transactions(), {'t': -1});
    });

    test('the account keeps the data of the device', () async {
      expect(await session.deleteAccount(), AccountDeletionResult.done);

      expect(account.isDeleted, isTrue);
      expect(cloud.ids('accounts'), isEmpty);
      expect(await device.transactions(), {'t': -1});
      expect(await device.sync.ownerUid, isNull);
      expect(appStateData[AppDataKey.onboarded], '1');
    });

    test('the account does not give the data to the next one', () async {
      expect(await session.deleteAccount(), AccountDeletionResult.done);
      account.chosen = 'other';

      expect(await signIn(), SignInResult.cancelled);
      expect(questions, ['upload']);
      expect(otherCloud.ids('transactions'), isEmpty);

      expect(
        await signIn(choice: LocalDataChoice.discard),
        SignInResult.newUser,
      );
      expect(await device.transactions(), isEmpty);
      expect(otherCloud.ids('transactions'), isEmpty);
    });

    test('the account needs to know that it is of the user', () async {
      account.verificationError = StateError('user-mismatch');
      expect(await session.deleteAccount(), AccountDeletionResult.notVerified);

      account
        ..verificationError = null
        ..chosen = null;
      expect(await session.deleteAccount(), AccountDeletionResult.cancelled);

      expect(account.isDeleted, isFalse);
      expect(cloud.ids('accounts'), {'mine'});
    });

    test('the account waits until the cloud is empty', () async {
      cloud.isOffline = true;
      expect(await session.deleteAccount(), AccountDeletionResult.cloudFailed);
      expect(account.isDeleted, isFalse);
      expect(device.uid, 'me');
    });

    test('the account can be tried again', () async {
      account.deletionError = StateError('network');
      expect(
        await session.deleteAccount(),
        AccountDeletionResult.accountFailed,
      );
      expect((await device.sync.syncNow()).status, SyncStatus.disabled);
      expect(cloud.ids('accounts'), isEmpty);

      account.deletionError = null;
      expect(await session.deleteAccount(), AccountDeletionResult.done);
      expect(await device.transactions(), {'t': -1});
    });
  });

  test('knows if there is something left to upload', () async {
    await signIn();
    await addAccount('mine');
    expect(await session.isEverythingInCloud(), isTrue);

    cloud.isOffline = true;
    await addAccount('more');
    expect(await session.isEverythingInCloud(), isFalse);
  });

  test('counts the movements that the cloud never has', () async {
    expect(await session.countPendingImports(), 0);
    await addPendingImport();
    expect(await session.countPendingImports(), 1);
  });
}

class _SecureStorage extends TestFlutterSecureStoragePlatform {
  _SecureStorage(super.data);

  bool isBroken = true;

  @override
  Future<void> deleteAll({required Map<String, String> options}) => isBroken
      ? throw PlatformException(code: 'keystore')
      : super.deleteAll(options: options);
}
