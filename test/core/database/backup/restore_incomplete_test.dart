import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/database/backup/database_rescue.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../../support/app_database.dart';
import '../../../support/file_picker.dart';

/// The previous versions exported the database file alone, so it may lack the
/// last changes, that were still in the WAL.
void main() {
  useAppDatabase();

  late String folder;
  var asked = 0;

  setUp(() async {
    folder = (await getApplicationDocumentsDirectory()).path;
    asked = 0;
    await addAccount('in the file');
  });

  Future<bool> refuse() async {
    asked++;
    return false;
  }

  Future<bool?> restore(String file) {
    selectFile(file);
    return BackupDatabaseService().importDatabase(confirmIncomplete: refuse);
  }

  Future<List<String>> accounts() async => [
    for (final account in await db.select(db.accounts).get()) account.id,
  ];

  /// What the previous versions exported: the database file, as it was.
  Future<String> exportAsBefore() async {
    await db.customSelect('PRAGMA wal_checkpoint(TRUNCATE)').get();
    return (await File(await db.databasePath).copy('$folder/old.db')).path;
  }

  test(
    'asks before restoring a database file that may be incomplete',
    () async {
      final old = await exportAsBefore();
      await addAccount('added later');

      expect(await restore(old), isNull);

      expect(asked, 1);
      expect(await accounts(), ['in the file', 'added later']);
    },
  );

  test('an export of before SQLite wrote its version in the file is not taken '
      'for a new database', () async {
    final old = await exportAsBefore();
    sqlite3.open(old)
      ..execute('PRAGMA user_version = 0')
      ..dispose();

    selectFile(old);
    expect(await BackupDatabaseService().importDatabase(), isTrue);

    final database = sqlite3.open(await db.databasePath);
    final version = database.userVersion;
    database.dispose();
    expect(version, db.schemaVersion);
  });

  test('does not ask for the copies of this version', () async {
    final zip = await BackupDatabaseService().exportDatabaseFile(folder);
    final vacuum = '$folder/vacuum.db';
    if (await File(vacuum).exists()) await File(vacuum).delete();
    await db.customStatement('VACUUM INTO ?', [vacuum]);

    expect(await restore(zip.path), isTrue);
    expect(await restore(vacuum), isTrue);
    expect(asked, 0);
  });

  test('does not ask for the rescued copy of before a restore', () async {
    final vacuum = '$folder/vacuum.db';
    if (await File(vacuum).exists()) await File(vacuum).delete();
    await db.customStatement('VACUUM INTO ?', [vacuum]);
    expect(await restore(vacuum), isTrue);

    final before = (await rescueDatabase()).singleWhere(
      (file) => file.path.endsWith('-before-restore.db'),
    );

    expect(await restore(before.path), isTrue);
    expect(asked, 0);
  });

  test('a file that is not a backup is rejected without asking', () async {
    final old = File(await exportAsBefore());
    final bytes = await old.readAsBytes();
    await old.writeAsBytes([...bytes.take(100), ...List.filled(3000, 7)]);

    await expectLater(
      restore(old.path),
      throwsA(isA<InvalidBackupException>()),
    );
    expect(asked, 0);
  });
}
