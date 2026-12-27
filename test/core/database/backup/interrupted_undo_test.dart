import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../../support/app_database.dart';
import '../../../support/file_picker.dart';

/// The app is closed while the new data is being copied over the current one:
/// SQLite rolls that copy back, so the current data does not change.
class _ClosedBeforeReplacing extends BackupDatabaseService {
  final reached = Completer<void>();

  @override
  Future<void> replaceDatabase(String dbPath, String newPath) async {
    if (dbPath == await db.databasePath) {
      reached.complete();
      await Completer<void>().future;
    }
    await super.replaceDatabase(dbPath, newPath);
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

  // The restore never ends, so this is the only test of the file
  test(
    'an undo cut before replacing the data keeps the copy to undo',
    () async {
      final folder = (await getApplicationDocumentsDirectory()).path;
      final old = '$folder/old.db';
      await addAccount('old');
      await db.customStatement('VACUUM INTO ?', [old]);
      await db.customStatement('DELETE FROM accounts');
      await addAccount('today');

      selectFile(old);
      expect(await BackupDatabaseService().importDatabase(), isTrue);

      final service = _ClosedBeforeReplacing();
      unawaited(service.undoLastRestore());
      await service.reached.future;

      // The next start of the app
      await BackupDatabaseService.recoverInterruptedRestore();

      expect(_accounts(await db.databasePath), ['old']);
      expect(_accounts(await db.preRestoreBackupPath), ['today']);
    },
  );
}
