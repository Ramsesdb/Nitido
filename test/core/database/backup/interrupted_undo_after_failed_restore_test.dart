import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../../support/app_database.dart';
import '../../../support/file_picker.dart';

/// The phone fills up: the restore can not go back, and can not write anymore.
class _FullPhone extends BackupDatabaseService {
  Database? locked;

  @override
  Future<void> replaceDatabase(String dbPath, String newPath) async {
    if (newPath.endsWith('.complete')) {
      locked = sqlite3.open(dbPath)..execute('BEGIN IMMEDIATE');
      throw const FileSystemException('No space');
    }
    await super.replaceDatabase(dbPath, newPath);
  }

  void freeSpace() => locked!
    ..execute('ROLLBACK')
    ..dispose();
}

/// The app is closed while the data to bring back is being made ready.
class _ClosedBeforeReplacing extends BackupDatabaseService {
  final reached = Completer<void>();

  @override
  Future<void> replaceDatabase(String dbPath, String newPath) async {
    await super.replaceDatabase(dbPath, newPath);
    if (!dbPath.endsWith('restored.db')) return;

    reached.complete();
    await Completer<void>().future;
  }
}

List<Object?> _accounts(String file) {
  final database = sqlite3.open(file);
  final names = [
    for (final row in database.select('SELECT name FROM accounts')) row['name'],
  ];
  database.dispose();
  return names;
}

void main() {
  useAppDatabase();

  // The undo never ends, so this is the only test of the file
  test('an undo cut after a restore that could not go back keeps the data of '
      'before', () async {
    final folder = (await getApplicationDocumentsDirectory()).path;
    final broken = '$folder/broken.db';
    await addAccount('backup');
    await db.customStatement('VACUUM INTO ?', [broken]);
    // It passes the checks, but it can not be migrated
    sqlite3.open(broken)
      ..execute(
        "UPDATE appData SET appDataValue = '20' WHERE appDataKey = 'dbVersion'",
      )
      ..dispose();
    await db.customStatement('DELETE FROM accounts');
    await addAccount('mine');

    final restore = _FullPhone();
    selectFile(broken);
    await expectLater(
      restore.importDatabase(),
      throwsA(isA<InvalidBackupException>()),
    );
    restore.freeSpace();

    // What the message says to do
    final undo = _ClosedBeforeReplacing();
    unawaited(undo.undoLastRestore());
    await undo.reached.future;

    // The next start of the app
    await BackupDatabaseService.recoverInterruptedRestore();

    final previous = await BackupDatabaseService().getPreviousDatabase();
    expect(_accounts(previous!.path), ['mine']);
  }, timeout: const Timeout(Duration(minutes: 2)));
}
