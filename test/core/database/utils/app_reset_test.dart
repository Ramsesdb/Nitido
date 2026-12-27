import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/backup/auto_backup_service.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/backup/backup_folder.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/database/utils/app_reset.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/services/ai/ai_credentials.dart';
import 'package:nitido/core/services/ai/ai_credentials_store.dart';
import 'package:nitido/core/services/ai/ai_provider_type.dart';
import 'package:nitido/core/services/auto_import/ai_mailbox/ai_mailbox.dart';
import 'package:nitido/core/services/auto_import/ai_mailbox/mailbox_config.dart';
import 'package:nitido/core/services/auto_import/binance/binance_credentials_store.dart';
import 'package:nitido/core/services/auto_import/capture/capture_event_log.dart';
import 'package:nitido/core/services/auto_import/capture/models/capture_event.dart';
import 'package:nitido/core/services/firebase_sync_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

import '../../../auto_import/support/fake_listener.dart';
import '../../../auto_import/support/fake_mailbox.dart';
import '../../../support/app_database.dart';
import '../../../support/fake_backup_saf.dart';
import '../../../support/held_backup_folder.dart';
import '../../../support/memory_cloud.dart';

void main() {
  useAppDatabase();

  late MemoryCloud cloud;
  late Device device;
  late FakeListener listener;

  setUp(() async {
    listener = FakeListener();
    FlutterSecureStorage.setMockInitialValues({});
    await AppDataService.instance.initializeGlobalStateMap();
    cloud = MemoryCloud();
    device = await Device.main(cloud);
  });

  Future<Map<String, int>> countRows() async => {
    for (final table in db.allTables)
      table.actualTableName:
          (await db
                  .customSelect('SELECT * FROM ${table.actualTableName}')
                  .get())
              .length,
  };

  test('there is nothing left in the device', () async {
    // Something in every table. The new ones have to be added here.
    await db.customStatement('PRAGMA foreign_keys = OFF');
    await addAccount('account');
    await addTransaction('t', -1, account: 'account');
    for (final table in db.allTables) {
      final columns = await db
          .customSelect('PRAGMA table_info(${table.actualTableName})')
          .get();
      final count = await db
          .customSelect('SELECT * FROM ${table.actualTableName} LIMIT 1')
          .get();
      if (count.isNotEmpty || table == db.appData) continue;

      await db.customStatement('PRAGMA ignore_check_constraints = ON');
      await db.customStatement(
        'INSERT INTO ${table.actualTableName} VALUES '
        '(${columns.map((c) => c.data['type'] == 'INTEGER' ? 1 : "'2026-01-01T00:00:00.000'").join(', ')})',
      );
    }
    await db.customStatement('PRAGMA ignore_check_constraints = OFF');
    await db.customStatement(
      'CREATE TABLE IF NOT EXISTS statement_import_batches (id TEXT)',
    );
    await db.customStatement(
      "INSERT INTO statement_import_batches VALUES ('old version')",
    );
    await db.customStatement('PRAGMA foreign_keys = ON');
    expect((await countRows()).values, everyElement(isPositive));

    final folder = File(await db.databasePath).parent;
    final receipt = File('${folder.path}/attachments/transaction/a.jpg');
    await receipt.create(recursive: true);
    await File(await db.preMigrationBackupPath).writeAsString('copy');
    await File(await db.preRestoreBackupPath).writeAsString('copy');
    await File(await db.keptRestoreCopyPath).writeAsString('copy');

    await HiddenModeService.instance.setPin('1234');
    await BinanceCredentialsStore.instance.save(apiKey: 'k', apiSecret: 's');
    await AiCredentialsStore.instance.saveCredentials(
      const AiCredentials(providerType: AiProviderType.gemini, apiKey: 'k'),
    );
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt('binance_lastsync_pay', 1);
    final savedPreferences = SharedPreferencesStorePlatform.instance;
    await savedPreferences.setValue('Int', 'flutter.from_other_process', 1);
    listener.add('text of the bank waiting to be read');
    CaptureEventLog.instance.log(
      CaptureEvent(
        id: 'event',
        timestamp: DateTime.now(),
        source: CaptureEventSource.sms,
        status: CaptureEventStatus.received,
      ),
    );

    expect(await resetApp(sync: device.sync), isTrue);

    final rows = await countRows();
    const seeded = {
      'categories',
      'currencies',
      'userSettings',
      'appData',
      // The value of the private mode, that is not uploaded
      'syncPending',
    };
    expect({
      for (final MapEntry(:key, :value) in rows.entries)
        if (value > 0) key,
    }, seeded);
    expect(await db.select(db.syncPending).map((r) => r.docId).get(), [
      'privateMode',
    ]);
    expect(
      await db.customSelect('SELECT * FROM statement_import_batches').get(),
      isEmpty,
    );

    expect(await receipt.parent.parent.exists(), isFalse);
    expect(await File(await db.preMigrationBackupPath).exists(), isFalse);
    expect(await File(await db.preRestoreBackupPath).exists(), isFalse);
    expect(await File(await db.keptRestoreCopyPath).exists(), isFalse);
    expect(await const FlutterSecureStorage().readAll(), isEmpty);
    // ignore: deprecated_member_use
    expect(await savedPreferences.getAll(), isEmpty);
    expect(CaptureEventLog.instance.events, isEmpty);
    expect(listener.queue, isEmpty);
    expect(listener.packages, isEmpty);

    // It starts like a new installation
    expect(HiddenModeService.instance.isLocked, isFalse);
    expect(appStateData, {AppDataKey.dbVersion: '${db.schemaVersion}'});
    expect(appStateSettings[SettingKey.accentColor], isNotNull);
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  });

  test('the deleted data is not in the files either', () async {
    await addAccount('very-private-name');
    await db.customSelect('PRAGMA wal_checkpoint(TRUNCATE)').get();

    await resetApp(sync: device.sync);

    final path = await db.databasePath;
    for (final file in [File(path), File('$path-wal')]) {
      if (!await file.exists()) continue;
      expect(
        String.fromCharCodes(await file.readAsBytes()),
        isNot(contains('very-private-name')),
      );
    }
  });

  test('the cloud keeps everything', () async {
    await addAccount('account');
    await addTransaction('t', -1, account: 'account');
    await device.sync.syncNow();
    expect(cloud.ids('transactions'), {'t'});

    await resetApp(sync: device.sync);
    expect(await device.sync.ownerUid, isNull);
    expect((await device.sync.syncNow()).status, SyncStatus.notOwner);

    await device.sync.claimOwnership();
    expect((await device.sync.syncNow()).status, SyncStatus.done);
    expect(cloud.ids('transactions'), {'t'});
    expect(await device.transactions(), {'t': -1});
  });

  for (final isDown in [false, true]) {
    test(
      'the mailbox of Claude ${isDown ? 'can not stop the deletion' : 'is '
                'emptied'}, and its keys are deleted',
      () async {
        final server = FakeMailbox();
        final mailbox = AiMailbox.instance..httpClient = server.client;
        addTearDown(mailbox.dispose);
        await mailbox.setUp();
        final config = mailbox.state.value.config!;
        server
          ..appKey = config.appKey
          ..aiKey = config.aiKey;
        await mailbox.connect('https://mailbox.test');
        server
          ..propose([{}])
          ..isDown = isDown;

        expect(await resetApp(sync: device.sync), isTrue);

        expect(server.wipes, isDown ? 0 : 1);
        expect(server.pending, hasLength(isDown ? 1 : 0));
        expect(await MailboxStore.instance.load(), isNull);
      },
    );
  }

  test('the automatic copies are turned off, but not deleted', () async {
    final autoBackup = AutoBackupService.instance;
    addTearDown(autoBackup.resetForTesting);
    final saf = FakeBackupSaf()..install();
    autoBackup.openFolder = SafBackupFolder.new;
    saf.files['nitido_autobackup_20260101_090000.zip'] = [1];
    final settings = UserSettingService.instance;
    await settings.setItem(
      SettingKey.autoBackupFolder,
      FakeBackupSaf.folderUri,
    );
    await settings.setItem(SettingKey.autoBackupEnabled, '1');

    await resetApp(sync: device.sync);

    expect(autoBackup.isEnabled, isFalse);
    expect(autoBackup.folder, isNull);
    // Android releases it with the URI of the tree that the user granted
    expect(saf.released, [FakeBackupSaf.treeUri]);
    expect(saf.files.keys, ['nitido_autobackup_20260101_090000.zip']);
  });

  /// Turns the automatic copies on, in a new folder
  Future<Directory> turnOnAutomaticCopies() async {
    final autoBackup = AutoBackupService.instance;
    addTearDown(autoBackup.resetForTesting);
    final folder = await Directory.systemTemp.createTemp('nitido_copies_');
    addTearDown(() => folder.delete(recursive: true));

    final settings = UserSettingService.instance;
    await settings.setItem(SettingKey.autoBackupFolder, folder.path);
    await settings.setItem(SettingKey.autoBackupKeep, '3');
    await settings.setItem(SettingKey.autoBackupEnabled, '1');
    return folder;
  }

  test('the data is not deleted while a copy is being saved', () async {
    final autoBackup = AutoBackupService.instance;
    final folder = await turnOnAutomaticCopies();
    await addAccount('account');
    final held = HeldBackupFolder(folder.path);
    addTearDown(() {
      if (!held.resume.isCompleted) held.resume.complete();
    });
    autoBackup.openFolder = (_) => held;
    final saving = autoBackup.backupNow();
    await held.writing.future;

    final deleting = resetApp(sync: device.sync);
    // More than enough for a reset that does not wait
    await Future<void>.delayed(const Duration(seconds: 2));
    expect((await countRows())['accounts'], 1);

    held.resume.complete();
    await saving;
    await deleting;
    expect((await countRows())['accounts'], 0);
  });

  test(
    'the copies made before deleting the data are not rotated away',
    () async {
      final autoBackup = AutoBackupService.instance;
      final folder = await turnOnAutomaticCopies();
      Set<String> copies() => {
        for (final file in folder.listSync()) file.uri.pathSegments.last,
      };
      await addAccount('account');
      await addTransaction('t', -1, account: 'account');
      for (var i = 0; i < 3; i++) {
        await autoBackup.backupNow();
      }
      final before = copies();
      expect(before, hasLength(3));

      await resetApp(sync: device.sync);

      // A new start, in the same folder
      final settings = UserSettingService.instance;
      await settings.setItem(SettingKey.autoBackupFolder, folder.path);
      await settings.setItem(SettingKey.autoBackupKeep, '3');
      await db
          .into(db.categories)
          .insertOnConflictUpdate(
            const CategoryInDB(
              id: 'category',
              name: 'category',
              iconId: 'wallet',
              color: '4385be',
              type: CategoryType.B,
              displayOrder: 0,
            ),
          );
      await addAccount('new');
      await addTransaction('new', -1, account: 'new');
      for (var i = 0; i < 4; i++) {
        await autoBackup.backupNow();
      }

      expect(copies(), containsAll(before));
      expect(copies(), hasLength(6));
    },
  );

  test('if the database fails nothing is deleted', () async {
    await addAccount('account');
    await BinanceCredentialsStore.instance.save(apiKey: 'k', apiSecret: 's');
    await UserSettingService.instance.setItem(
      SettingKey.autoImportEnabled,
      '1',
    );
    await db.customStatement(
      'CREATE TRIGGER no_deletion BEFORE DELETE ON currencies '
      "BEGIN SELECT RAISE(ABORT, 'no'); END",
    );

    await expectLater(resetApp(sync: device.sync), throwsA(anything));
    await db.customStatement('DROP TRIGGER no_deletion');

    expect((await device.accounts()).keys, ['account']);
    expect(await BinanceCredentialsStore.instance.hasCredentials(), isTrue);
    expect(appStateSettings[SettingKey.autoImportEnabled], '1');
    expect(await device.sync.ownerUid, 'me');

    // The changes are still tracked
    await addAccount('another');
    await device.sync.syncNow();
    expect(cloud.ids('accounts'), {'account', 'another'});
    await UserSettingService.instance.setItem(
      SettingKey.autoImportEnabled,
      '0',
    );
  });
}
