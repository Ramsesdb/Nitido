import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/backup/auto_backup_service.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/category/category_service.dart';
import 'package:nitido/core/database/services/currency/currency_service.dart';
import 'package:nitido/core/database/services/shared/key_value_service.dart'
    show onGlobalAppStateRefresh;
import 'package:nitido/core/database/services/user-setting/default_transaction_values.service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/private_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/database/sql/initial/seed.dart';
import 'package:nitido/core/services/auto_import/ai_mailbox/ai_mailbox.dart';
import 'package:nitido/core/services/auto_import/auto_import_controller.dart';
import 'package:nitido/core/services/auto_import/capture/capture_event_log.dart';
import 'package:nitido/core/services/auto_import/capture/native_capture.dart';
import 'package:nitido/core/services/auto_import/dedupe/fingerprint_registry.dart';
import 'package:nitido/core/services/auto_import/orchestrator/capture_orchestrator.dart';
import 'package:nitido/core/services/firebase_sync/sync_tables.dart';
import 'package:nitido/core/services/firebase_sync_service.dart';
import 'package:nitido/core/utils/logger.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Whether something outside of the database is still waiting to be deleted. It
/// is not in the database so it does not travel in the backups.
const _unfinishedKey = 'reset_unfinished';

/// Leaves this device as in a fresh install: without accounts, transactions,
/// receipts, settings, keys or PIN. What is in the cloud is not touched, nor the
/// backups that are in folders of the user.
///
/// If the database can not be emptied it throws, and nothing was deleted.
/// Returns `false` if something else (a file, a key...) could not be deleted:
/// the user has to know it, and [finishReset] tries it again.
Future<bool> resetApp({FirebaseSyncService? sync}) {
  final autoBackup = AutoBackupService.instance;

  // No automatic copies while the data is being deleted. The settings of a
  // fresh install have them off.
  return autoBackup.withoutBackups(() async {
    final backupFolder = autoBackup.folder;
    final isComplete = await _resetApp(sync);

    if (backupFolder != null) await autoBackup.releaseFolder(backupFolder);

    return isComplete;
  });
}

Future<bool> _resetApp(FirebaseSyncService? sync) async {
  final db = AppDB.instance;
  final preferences = await SharedPreferences.getInstance();

  try {
    await _stopCapture();
    // Nor is anything of the mailbox of Claude saved meanwhile
    await AiMailbox.instance.pause().timeout(const Duration(minutes: 2));
    await (sync ?? FirebaseSyncService.instance).forgetLocalData(() async {
      await _resetDatabase();
      // Before the database is committed, in case the app is closed just after
      await preferences.setBool(_unfinishedKey, true);
    });
  } catch (_) {
    await preferences.remove(_unfinishedKey);
    await _reloadSettings();
    AiMailbox.instance.resume();
    await _resumeCapture();
    rethrow;
  }

  final isComplete = await _deleteOutsideDatabase();

  DefaultTransactionValuesService.lastCreatedTransaction.value = null;
  await _reloadSettings();
  await PrivateModeService.instance.setPrivateMode(false);
  await HiddenModeService.instance.init();
  await LocaleSettings.useDeviceLocale();
  AiMailbox.instance.resume();

  db.markTablesUpdated(db.allTables);
  onGlobalAppStateRefresh?.call();

  return isComplete;
}

/// Whether [resetApp] did not finish deleting: what is outside of the database,
/// like the keys, is still of the deleted data.
Future<bool> isResetUnfinished() async =>
    (await SharedPreferences.getInstance()).getBool(_unfinishedKey) == true;

/// Deletes what a previous [resetApp] could not, or did not have time to.
/// Returns whether there is nothing left.
///
/// Call it before the device is used again: it can not tell the new keys and
/// files from the old ones. With [isLastTry], it will not be tried again.
Future<bool> finishReset({bool isLastTry = false}) async {
  final preferences = await SharedPreferences.getInstance();
  if (preferences.getBool(_unfinishedKey) != true) return true;

  final isComplete = await _deleteOutsideDatabase();
  if (isLastTry) await preferences.remove(_unfinishedKey);

  return isComplete;
}

/// Empties only the database, to fill it again from the cloud. The settings
/// that are only of this device stay, and the user does not see the intro
/// again.
Future<void> emptyDatabase(FirebaseSyncService sync) =>
    AiMailbox.instance.withoutCollecting(() => _emptyDatabase(sync));

Future<void> _emptyDatabase(FirebaseSyncService sync) async {
  final db = AppDB.instance;

  await sync.forgetLocalData(() async {
    final settings = await db.select(db.userSettings).get();

    await _resetDatabase();
    for (final setting in settings) {
      if (!isOnlyLocal('userSettings', setting.settingKey.name)) continue;
      await db.into(db.userSettings).insertOnConflictUpdate(setting);
    }
    await db.customStatement('INSERT INTO appData VALUES (?, ?), (?, ?)', [
      for (final key in [AppDataKey.introSeen, AppDataKey.onboarded]) ...[
        key.name,
        '1',
      ],
    ]);
  });

  await _reloadSettings();
  db.markTablesUpdated(db.allTables);
  onGlobalAppStateRefresh?.call();
}

Future<bool> _deleteOutsideDatabase() async {
  final db = AppDB.instance;
  final preferences = await SharedPreferences.getInstance();

  var isComplete = true;
  Future<void> delete(String what, Future<void> Function() action) async {
    try {
      await action().timeout(const Duration(seconds: 30));
    } catch (e, stack) {
      isComplete = false;
      Logger.recordError(e, stack, reason: 'Reset: can not delete $what');
    }
  }

  // The deleted rows would still be in the free pages of the file
  await delete('the free pages', () async {
    await db.customStatement('VACUUM');
    await db.customSelect('PRAGMA wal_checkpoint(TRUNCATE)').get();
  });
  // Before its keys are deleted. It does not make the reset incomplete: what is
  // left there expires
  await AiMailbox.instance.wipeForReset();
  await delete(
    'the keys',
    const FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
    ).deleteAll,
  );
  await delete('the preferences', () async {
    // These two would write again what they have in memory
    await FingerprintRegistry.instance.clear();
    await CaptureEventLog.instance.clear();
    // The auto-import saves its own from another process
    await preferences.reload();
    for (final key in preferences.getKeys()) {
      if (key != _unfinishedKey) await preferences.remove(key);
    }
  });
  // The notifications of the banks that Android keeps until they are read
  await delete(
    'the texts of the banks',
    () => NativeCapture.instance.configure(packages: {}, smsSenders: {}),
  );
  await delete('the files', _deleteFiles);
  await delete('the cache of Firestore', _deleteFirestoreCache);

  if (isComplete) await preferences.remove(_unfinishedKey);

  return isComplete;
}

Future<void> _resetDatabase() async {
  final db = AppDB.instance;
  db.dataGeneration++;

  // Asking SQLite also covers the tables that only the old versions used
  final tables = await db
      .customSelect(
        "SELECT name FROM sqlite_master WHERE type = 'table' "
        "AND name NOT LIKE 'sqlite_%' AND name NOT IN ('appData', "
        "'android_metadata')",
      )
      .map((row) => row.read<String>('name'))
      .get();

  for (final table in tables) {
    await db.customStatement('DELETE FROM "$table"');
  }

  // The app can not start without its version. The other one is how the
  // synchronization knows that these changes are not for the cloud.
  await db.customStatement(
    'DELETE FROM appData WHERE appDataKey NOT IN (?, ?)',
    [AppDataKey.dbVersion.name, AppDataKey.syncApplying.name],
  );

  await db.customStatement(await settingsInitialSeedSQL());
  await CategoryService.instance.initializeCategories();
  await CurrencyService.instance.initializeCurrencies();
}

Future<void> _reloadSettings() async {
  await UserSettingService.instance.initializeGlobalStateMap();
  await AppDataService.instance.initializeGlobalStateMap();
}

/// Stops reading the banks, and waits for what is being read so it is not saved
/// after deleting everything.
Future<void> _stopCapture() async {
  // Only in memory, so nobody starts it again in the meantime
  appStateSettings[SettingKey.autoImportEnabled] = '0';
  final orchestrator = CaptureOrchestrator.instance;
  await orchestrator.clearSources();
  await orchestrator.waitForReading().timeout(const Duration(minutes: 1));
}

Future<void> _resumeCapture() => AutoImportController.instance.refresh();

Future<void> _deleteFiles() async {
  final documents = await getApplicationDocumentsDirectory();
  final preRestoreBackup = await AppDB.instance.preRestoreBackupPath;

  for (final path in [
    await AppDB.instance.preMigrationBackupPath,
    preRestoreBackup,
    '$preRestoreBackup.tmp',
    await AppDB.instance.completeRestoreCopyPath,
    await AppDB.instance.keptRestoreCopyPath,
  ]) {
    final backup = File(path);
    if (await backup.exists()) await backup.delete();
  }

  final attachments = Directory(p.join(documents.path, 'attachments'));
  if (await attachments.exists()) await attachments.delete(recursive: true);

  // The exported files and the backups that the user picked leave a copy here.
  // In a computer this folder is shared with the other apps.
  if (Platform.isAndroid || Platform.isIOS) {
    await for (final entity in (await getTemporaryDirectory()).list()) {
      await entity.delete(recursive: true);
    }
  }
}

/// Firestore keeps a copy of everything that it has downloaded.
Future<void> _deleteFirestoreCache() async {
  if (Firebase.apps.isEmpty) return;

  final firestore = FirebaseFirestore.instance;
  await firestore.terminate();
  await firestore.clearPersistence();
}
