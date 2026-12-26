import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/auth/session_service.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/services/auto_import/binance/binance_credentials_store.dart';
import 'package:nitido/core/services/firebase_sync/sync_store.dart';
import 'package:nitido/core/services/firebase_sync_service.dart';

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
    FlutterSecureStorage.setMockInitialValues({});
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
    chooseData: () async {
      questions.add('choose');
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

    test('uploads what was written without an account', () async {
      await addAccount('mine');

      expect(await signIn(), SignInResult.returningUser);
      expect(questions, isEmpty);
      expect(cloud.ids('accounts'), {'mine'});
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
        await signIn(choice: LocalDataChoice.merge),
        SignInResult.returningUser,
      );
      expect((await device.accounts()).keys, {'mine', 'cloud'});
      expect(cloud.ids('accounts'), {'mine', 'cloud'});
    });

    test('with data in both sides can use the one of the cloud', () async {
      await fillCloud(cloud);
      await addAccount('mine');

      expect(
        await signIn(choice: LocalDataChoice.useCloud),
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
}
