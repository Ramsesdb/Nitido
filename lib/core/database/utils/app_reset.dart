import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:nitido/core/database/app_db.dart';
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
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/services/auto_import/background/nitido_background_service.dart';
import 'package:nitido/core/services/auto_import/capture/capture_event_log.dart';
import 'package:nitido/core/services/auto_import/dedupe/fingerprint_registry.dart';
import 'package:nitido/core/services/auto_import/orchestrator/capture_orchestrator.dart';
import 'package:nitido/core/services/firebase_sync_service.dart';
import 'package:nitido/core/utils/logger.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Leaves this device as in a fresh install: without accounts, transactions,
/// receipts, settings, keys or PIN. What is in the cloud is not touched.
///
/// If the database can not be emptied it throws, and nothing was deleted.
/// Returns `false` if something else (a file, a key...) could not be deleted:
/// the app can be used, but the user has to know it.
Future<bool> resetApp({FirebaseSyncService? sync}) async {
  final db = AppDB.instance;

  try {
    await _stopCapture();
    await (sync ?? FirebaseSyncService.instance).forgetLocalData(
      _resetDatabase,
    );
  } catch (_) {
    await _reloadSettings();
    await _resumeCapture();
    rethrow;
  }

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
    await (await SharedPreferences.getInstance()).clear();
  });
  await delete('the files', _deleteFiles);
  await delete('the cache of Firestore', _deleteFirestoreCache);

  DefaultTransactionValuesService.lastCreatedTransaction.value = null;
  await _reloadSettings();
  await PrivateModeService.instance.setPrivateMode(false);
  await HiddenModeService.instance.init();
  await LocaleSettings.useDeviceLocale();

  db.markTablesUpdated(db.allTables);
  onGlobalAppStateRefresh?.call();

  return isComplete;
}

Future<void> _resetDatabase() async {
  final db = AppDB.instance;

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

/// The auto-import writes from another process, so it has to be stopped before
/// deleting anything.
Future<void> _stopCapture() async {
  // Only in memory, so nobody starts it again in the meantime
  appStateSettings[SettingKey.autoImportEnabled] = '0';
  await CaptureOrchestrator.instance.clearSources();

  final service = NitidoBackgroundService.instance;
  await service.initialize();

  for (var i = 0; await service.isRunning(); i++) {
    if (i == 40) throw StateError('The auto-import does not stop');

    // It does not listen until some seconds after starting
    await service.stopService();
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }
}

Future<void> _resumeCapture() async {
  if (appStateSettings[SettingKey.autoImportEnabled] != '1') return;

  await CaptureOrchestrator.instance.applySettings(
    channels: {CaptureChannel.notification},
  );
  await NitidoBackgroundService.instance.startService();
}

Future<void> _deleteFiles() async {
  final documents = await getApplicationDocumentsDirectory();
  final preMigrationBackup = File(await AppDB.instance.preMigrationBackupPath);

  if (await preMigrationBackup.exists()) await preMigrationBackup.delete();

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
