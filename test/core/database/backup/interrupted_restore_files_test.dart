import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../../support/app_database.dart';
import '../../../support/file_picker.dart';

/// The app is closed just after the data was replaced: nothing else of the
/// restore runs.
class _ClosedWhileRestoring extends BackupDatabaseService {
  final reached = Completer<void>();

  @override
  Future<void> replaceDatabase(String dbPath, String newPath) async {
    await super.replaceDatabase(dbPath, newPath);
    if (dbPath != await db.databasePath) return;

    reached.complete();
    await Completer<void>().future;
  }
}

void main() {
  useAppDatabase();

  // The restore never ends, so this is the only test of the file
  test(
    'a restore cut after the data got in has its receipts, and the automatic '
    'copies off',
    () async {
      final folder = (await getApplicationDocumentsDirectory()).path;
      const receipt = 'attachments/transaction/coffee/r.jpg';
      await addAccount('account');
      await addTransaction('coffee', -2, account: 'account');
      await File('$folder/$receipt').create(recursive: true);
      await File('$folder/$receipt').writeAsBytes([1, 2, 3]);
      await db.customStatement(
        'INSERT INTO attachments (id, ownerType, ownerId, localPath, mimeType, '
        "sizeBytes, createdAt) VALUES ('r', 'transaction', 'coffee', "
        "'$receipt', 'image/jpeg', 3, '2024-01-01T00:00:00.000')",
      );
      final settings = UserSettingService.instance;
      await settings.setItem(SettingKey.autoBackupFolder, 'content://folder');
      await settings.setItem(SettingKey.autoBackupEnabled, '1');
      await AppDataService.instance.setItem(
        AppDataKey.autoBackupSavedCopies,
        'nitido_autobackup_20240101_000000.zip',
      );
      final backup = await BackupDatabaseService().exportDatabaseFile(folder);

      // As in a new phone
      await db.customStatement('DELETE FROM attachments');
      await File('$folder/$receipt').delete();

      final restore = _ClosedWhileRestoring();
      selectFile(backup.path);
      unawaited(restore.importDatabase());
      await restore.reached.future;

      // The next start of the app
      await BackupDatabaseService.recoverInterruptedRestore();

      expect(File('$folder/$receipt').existsSync(), isTrue);
      // The app database is still held by the restore that never ends
      final database = sqlite3.open(await db.databasePath);
      final enabled = database.select(
        'SELECT settingValue FROM userSettings WHERE settingKey = '
        "'autoBackupEnabled'",
      );
      final savedCopies = database.select(
        'SELECT appDataValue FROM appData WHERE appDataKey = '
        "'autoBackupSavedCopies'",
      );
      database.dispose();
      expect(enabled.single['settingValue'], '0');
      expect([
        for (final row in savedCopies) row['appDataValue'],
      ], everyElement(isNull));
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
