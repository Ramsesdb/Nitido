import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../../support/app_database.dart';
import '../../../support/file_picker.dart';

/// Can not copy the previous data back, as if the phone had no space left.
class _NoWayBack extends BackupDatabaseService {
  @override
  Future<void> replaceDatabase(String dbPath, String newPath) {
    if (newPath.endsWith('.complete')) {
      throw const FileSystemException('No space');
    }
    return super.replaceDatabase(dbPath, newPath);
  }
}

/// Can not write in the database of the app anymore.
class _FullPhone extends BackupDatabaseService {
  @override
  Future<void> replaceDatabase(String dbPath, String newPath) async {
    if (dbPath == await db.databasePath) {
      throw const FileSystemException('No space');
    }
    return super.replaceDatabase(dbPath, newPath);
  }
}

/// Something else deletes the temporary files while the data is replaced.
class _TemporaryFilesGone extends BackupDatabaseService {
  @override
  Future<void> replaceDatabase(String dbPath, String newPath) async {
    await super.replaceDatabase(dbPath, newPath);
    if (dbPath == await db.databasePath) {
      await File(newPath).parent.delete(recursive: true);
    }
  }
}

void main() {
  useAppDatabase();

  test(
    'a restore that got in is not an error if the temporary files can not be '
    'deleted',
    () async {
      final folder = (await getApplicationDocumentsDirectory()).path;
      final backup = File('$folder/temporary.db');
      if (await backup.exists()) await backup.delete();
      await db.customStatement('VACUUM INTO ?', [backup.path]);

      selectFile(backup.path);
      expect(await _TemporaryFilesGone().importDatabase(), isTrue);
    },
  );

  test('a copy that fails leaves the data and the copy to undo', () async {
    final folder = (await getApplicationDocumentsDirectory()).path;
    final backup = '$folder/backup.db';
    await db.customStatement('VACUUM INTO ?', [backup]);
    await addAccount('mine');
    // Of an earlier restore
    final earlier = File(await db.preRestoreBackupPath);
    await earlier.writeAsString('earlier');

    selectFile(backup);
    await expectLater(
      _FullPhone().importDatabase(),
      throwsA(
        isA<InvalidBackupException>().having(
          (error) => error.message,
          'message',
          t.backup.import.storage_failed,
        ),
      ),
    );

    expect(await earlier.readAsString(), 'earlier');
    expect(
      [for (final account in await db.select(db.accounts).get()) account.id],
      ['mine'],
    );
  });

  test('the data is kept if a failed restore can not be undone', () async {
    final folder = (await getApplicationDocumentsDirectory()).path;
    // It passes the checks, but it can not be migrated
    final broken = '$folder/broken.db';
    await db.customStatement('VACUUM INTO ?', [broken]);
    sqlite3.open(broken)
      ..execute(
        "UPDATE appData SET appDataValue = '20' WHERE appDataKey = 'dbVersion'",
      )
      ..dispose();
    await addAccount('mine');

    selectFile(broken);
    await expectLater(
      _NoWayBack().importDatabase(),
      throwsA(
        isA<InvalidBackupException>().having(
          (error) => error.message,
          'message',
          t.backup.import.rollback_failed,
        ),
      ),
    );
    // Nothing left to finish at the next start
    expect(
      await db
          .customSelect(
            "SELECT * FROM appData WHERE appDataKey = 'unfinishedRestore'",
          )
          .get(),
      isEmpty,
    );

    await BackupDatabaseService().undoLastRestore();

    expect(
      [for (final account in await db.select(db.accounts).get()) account.id],
      ['mine'],
    );
  });
}
