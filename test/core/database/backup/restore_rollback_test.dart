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
    if (newPath.endsWith('.tmp')) throw const FileSystemException('No space');
    return super.replaceDatabase(dbPath, newPath);
  }
}

void main() {
  useAppDatabase();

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

    await BackupDatabaseService().undoLastRestore();

    expect(
      [for (final account in await db.select(db.accounts).get()) account.id],
      ['mine'],
    );
  });
}
