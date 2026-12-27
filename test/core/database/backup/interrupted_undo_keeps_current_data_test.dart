import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../../support/app_database.dart';
import '../../../support/file_picker.dart';

/// Can not copy the previous data back, as if the phone had no space left.
class _NoWayBack extends BackupDatabaseService {
  @override
  Future<void> replaceDatabase(String dbPath, String newPath) {
    if (newPath.contains('pre_restore.db')) {
      throw const FileSystemException('No space');
    }
    return super.replaceDatabase(dbPath, newPath);
  }
}

/// The app is closed just after the data was replaced.
class _ClosedWhileUndoing extends BackupDatabaseService {
  final reached = Completer<void>();

  @override
  Future<void> replaceDatabase(String dbPath, String newPath) async {
    await super.replaceDatabase(dbPath, newPath);
    if (dbPath != await db.databasePath) return;

    reached.complete();
    await Completer<void>().future;
  }
}

List<Object?> _accounts(File file) {
  final database = sqlite3.open(file.path);
  final names = [
    for (final row in database.select('SELECT name FROM accounts')) row['name'],
  ];
  database.dispose();
  return names;
}

void main() {
  useAppDatabase();

  // The undo never ends, so this is the only test of the file
  test('an undo cut after a restore that could not go back keeps what was '
      'written since', () async {
    final folder = (await getApplicationDocumentsDirectory()).path;
    final broken = '$folder/broken.db';
    await addAccount('backup');
    await db.customStatement('VACUUM INTO ?', [broken]);
    // It passes the checks, but it can not be migrated while there is no space
    sqlite3.open(broken)
      ..execute(
        "UPDATE appData SET appDataValue = '32' WHERE appDataKey = 'dbVersion'",
      )
      ..execute(
        'CREATE TRIGGER nospace BEFORE UPDATE ON appData '
        "WHEN NEW.appDataKey = 'dbVersion' "
        "BEGIN SELECT RAISE(ABORT, 'database or disk is full'); END",
      )
      ..dispose();
    await db.customStatement('DELETE FROM accounts');
    await addAccount('mine');

    selectFile(broken);
    await expectLater(
      _NoWayBack().importDatabase(),
      throwsA(isA<InvalidBackupException>()),
    );

    // Space is freed, the app is opened again and used
    await db.customStatement('DROP TRIGGER nospace');
    await db.migrateDB(32, db.schemaVersion);
    await addAccount('later');

    final undo = _ClosedWhileUndoing();
    unawaited(undo.undoLastRestore());
    await undo.reached.future;

    // The next start of the app
    await BackupDatabaseService.recoverInterruptedRestore();

    final service = BackupDatabaseService();
    final previous = await service.getPreviousDatabase();
    expect(_accounts(previous!), ['backup', 'later']);
    final failed = await service.getFailedRestoreDatabase();
    expect(_accounts(failed!), ['mine']);
  }, timeout: const Timeout(Duration(minutes: 2)));
}
