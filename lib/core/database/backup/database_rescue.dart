import 'dart:io';

import 'package:intl/intl.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

/// Copies the data of the user to a temporary folder, for when the app could not
/// open or migrate the database. It does not use the connection of [AppDB].
///
/// Returns the database, that can be imported later. If SQLite can not read it,
/// returns its files as they are. The copies made before the last migration and
/// before the last restore also go, if there are any.
Future<List<File>> rescueDatabase() async {
  final databasePath = await AppDB.instance.databasePath;
  final preMigrationPath = await AppDB.instance.preMigrationBackupPath;
  final preRestorePath = await AppDB.instance.preRestoreBackupPath;

  final folder = await (await getTemporaryDirectory()).createTemp('rescue_');
  final name = 'nitido-${DateFormat('yyyyMMdd-HHmmss').format(DateTime.now())}';

  Future<List<File>> copyExisting(Map<String, String> names) async => [
    for (final MapEntry(key: source, value: target) in names.entries)
      if (await File(source).exists())
        await File(source).copy(path.join(folder.path, target)),
  ];

  // The copies of before a restore are made page by page, so they look like a
  // database in use, that may lack the last changes: written again in one file
  Future<List<File>> copyDatabase(String source, String target) async =>
      await _copyWithSqlite(source, path.join(folder.path, target)) ??
      await copyExisting({source: target});

  return [
    ...await _copyWithSqlite(
          databasePath,
          path.join(folder.path, '$name.db'),
        ) ??
        // The last changes may be only in the WAL
        await copyExisting({
          databasePath: '$name-damaged.db',
          '$databasePath-wal': '$name-damaged.db-wal',
          '$databasePath-shm': '$name-damaged.db-shm',
        }),
    ...await copyExisting({preMigrationPath: '$name-before-update.db'}),
    ...await copyDatabase(preRestorePath, '$name-before-restore.db'),
    // A restore that was cut in the middle leaves one of these, unless it was
    // recovered at the start
    ...await copyExisting({
      '$preRestorePath.tmp': '$name-before-restore-unfinished.db',
    }),
    ...await copyDatabase(
      await AppDB.instance.completeRestoreCopyPath,
      '$name-before-restore-cut.db',
    ),
    ...await copyDatabase(
      await AppDB.instance.keptRestoreCopyPath,
      '$name-before-failed-restore.db',
    ),
  ];
}

Future<List<File>?> _copyWithSqlite(String from, String to) async {
  if (!await File(from).exists()) return [];

  try {
    final database = sqlite.sqlite3.open(from, mode: sqlite.OpenMode.readWrite);
    try {
      database.execute('PRAGMA busy_timeout = 5000;');
      database.execute('VACUUM INTO ?', [to]);
    } finally {
      database.dispose();
    }
    return [File(to)];
  } on sqlite.SqliteException {
    final incomplete = File(to);
    if (await incomplete.exists()) await incomplete.delete();
    return null;
  }
}
