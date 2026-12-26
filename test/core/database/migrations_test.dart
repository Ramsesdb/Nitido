import 'dart:io';

import 'package:drift/native.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:sqlite3/sqlite3.dart';

class _FakeFilePicker extends FilePicker {
  _FakeFilePicker(this.path);

  final String path;

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    dynamic Function(FilePickerStatus)? onFileLoading,
    bool? allowCompression = false,
    int compressionQuality = 0,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async =>
      FilePickerResult([PlatformFile(name: 'backup', size: 0, path: path)]);
}

/// Runs the real migrations of the app, by restoring databases of older
/// versions (they are migrated in the same way when the app is updated).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempRoot;
  final db = AppDB.instance;

  setUpAll(() async {
    tempRoot = await Directory.systemTemp.createTemp('nitido_migrations_test_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => tempRoot.path,
        );

    // Create the database, as it is always open when restoring a backup
    await db.customSelect('SELECT 1').get();
  });

  tearDownAll(() async {
    await db.close();
    await tempRoot.delete(recursive: true);
  });

  /// Migrates a copy of the sample database of the version [from]. When it
  /// reaches the version of a key of [changes], it applies those changes.
  Future<File> sample({
    required int from,
    required int to,
    Map<int, List<String>> changes = const {},
  }) async {
    final file = await File(
      'assets/sql/samples/v${from}_sample.db',
    ).copy('${tempRoot.path}/sample.db');
    final database = sqlite3.open(file.path);

    void apply(int version) => changes[version]?.forEach(database.execute);

    apply(from);
    for (var version = from + 1; version <= to; version++) {
      if (version == 10) continue;
      splitSQLStatements(
        File('assets/sql/migrations/v$version.sql').readAsStringSync(),
      ).forEach(database.execute);
      database.execute(
        "UPDATE appData SET appDataValue = '$version' "
        "WHERE appDataKey = 'dbVersion'",
      );
      apply(version);
    }

    database.dispose();
    return file;
  }

  Future<void> restore(File backup) async {
    FilePicker.platform = _FakeFilePicker(backup.path);
    expect(await BackupDatabaseService().importDatabase(), isTrue);
  }

  Future<List<Map<String, Object?>>> select(String sql) async =>
      (await db.customSelect(sql).get()).map((row) => row.data).toList();

  const tagEverything = [
    "INSERT INTO tags (id, name, color, displayOrder) VALUES ('t', 'Tag', 'ff0000', 1)",
    "INSERT INTO transactionTags SELECT id, 't' FROM transactions",
  ];

  // The table and the columns that the first versions of Nitido had, and that
  // no migration creates
  const auditData = [
    'CREATE TABLE users (id TEXT NOT NULL PRIMARY KEY, email TEXT NOT NULL, '
        "displayName TEXT, role TEXT NOT NULL DEFAULT 'user', "
        'createdAt TEXT NOT NULL, lastLogin TEXT)',
    'ALTER TABLE transactions ADD COLUMN createdBy TEXT REFERENCES users(id)',
    'ALTER TABLE transactions ADD COLUMN modifiedBy TEXT REFERENCES users(id)',
    "ALTER TABLE transactions ADD COLUMN createdAt TEXT NOT NULL DEFAULT '2024-01-01'",
    'ALTER TABLE transactions ADD COLUMN modifiedAt TEXT',
  ];

  String pendingImport(String id, String status, {String? ref}) =>
      'INSERT INTO pendingImports (id, accountId, amount, currencyId, date, '
      'type, rawText, channel, status, bankRef, createdTransactionId) SELECT '
      "'$id', accountID, 1, 'USD', date, 'E', '', 'sms', '$status', "
      "${ref == null ? 'NULL' : "'$ref'"}, id FROM transactions LIMIT 1";

  for (final version in [4, 5, 6, 7, 8]) {
    test('migrates a database of the version $version', () async {
      final backup = await sample(from: version, to: version);
      await restore(backup);

      final original = sqlite3.open(backup.path);
      for (final table in ['accounts', 'transactions', 'categories']) {
        expect(
          await select('SELECT id FROM $table ORDER BY id'),
          original.select('SELECT id FROM $table ORDER BY id'),
          reason: table,
        );
      }
      expect(
        await select('SELECT SUM(value) AS total FROM transactions'),
        original.select('SELECT SUM(value) AS total FROM transactions'),
      );
      original.dispose();

      // It can be read by the app
      expect(await db.select(db.transactions).get(), isNotEmpty);
      expect(await select('PRAGMA foreign_key_check'), isEmpty);
      expect(await select('PRAGMA foreign_keys'), [
        {'foreign_keys': 1},
      ]);
    });
  }

  test('keeps the tags and the links between tables', () async {
    await restore(
      await sample(
        from: 8,
        to: 17,
        changes: {
          16: auditData,
          17: [...tagEverything, pendingImport('p', 'confirmed', ref: '1')],
        },
      ),
    );

    final transactions = await db.select(db.transactions).get();
    final tags = await db.select(db.transactionTags).get();
    expect(
      tags.map((e) => e.transactionID),
      unorderedEquals(transactions.map((e) => e.id)),
    );

    final pendingImports = await db.select(db.pendingImports).get();
    expect(pendingImports.single.createdTransactionId, isNotNull);
  });

  test('ends with the same schema as a fresh install', () async {
    await restore(await sample(from: 8, to: 8));

    final fresh = AppDB.forTesting(NativeDatabase.memory());
    addTearDown(fresh.close);

    Future<Map<String, Object>> schema(AppDB database) async {
      Future<List<Map<String, Object?>>> read(String sql) async =>
          (await database.customSelect(sql).get()).map((e) => e.data).toList();

      return {
        for (final table in database.allTables.map((e) => e.actualTableName))
          table: {
            'columns': {
              for (final column in await read('PRAGMA table_info($table)'))
                column['name'],
            },
            'references': {
              for (final key in await read('PRAGMA foreign_key_list($table)'))
                '${key['from']} -> ${key['table']} ${key['on_delete']}',
            },
            'unique indexes': {
              for (final index in await read('PRAGMA index_list($table)'))
                if (index['unique'] == 1 && index['origin'] == 'c')
                  index['name'],
            },
          },
        'indexes': {
          for (final index in await read(
            "SELECT name FROM sqlite_master WHERE type = 'index' "
            'AND sql IS NOT NULL',
          ))
            index['name'],
        },
        'tables': {
          for (final table in await read(
            "SELECT name FROM sqlite_master WHERE type = 'table'",
          ))
            table['name'],
        },
      };
    }

    final migrated = await schema(db);

    // Left behind by an old version of Monekin
    ((migrated['transactionFilterSets']! as Map)['columns'] as Set).remove(
      'isRecurrent',
    );

    expect(migrated, await schema(fresh));
  });

  test('accepts bank references that were imported twice', () async {
    await restore(
      await sample(
        from: 8,
        to: 28,
        changes: {
          16: auditData,
          28: [
            pendingImport('confirmed', 'confirmed', ref: '1'),
            pendingImport('rejected', 'rejected', ref: '1'),
            pendingImport('pending', 'pending', ref: '1'),
            pendingImport('oldest', 'pending', ref: '2'),
            pendingImport('newest', 'pending', ref: '2'),
            pendingImport('without ref', 'pending'),
          ],
        },
      ),
    );

    expect(
      {
        for (final pendingImport in await db.select(db.pendingImports).get())
          pendingImport.id: pendingImport.bankRef,
      },
      {'confirmed': '1', 'rejected': null, 'oldest': '2', 'without ref': null},
    );
  });

  test('does nothing if another process has already migrated it', () async {
    await restore(await sample(from: 8, to: 8));
    final before = await db.select(db.transactions).get();

    // The version was read before the other process finished
    await db.migrateDB(8, db.schemaVersion);

    expect(await db.select(db.transactions).get(), before);
  });

  test('keeps a copy of the database as it was', () async {
    await restore(await sample(from: 8, to: 8));

    final copy = sqlite3.open(
      '${tempRoot.path}/pre_migration.db',
      mode: OpenMode.readOnly,
    );
    addTearDown(copy.dispose);

    expect(
      copy.select(
        "SELECT appDataValue FROM appData WHERE appDataKey = 'dbVersion'",
      ),
      [
        {'appDataValue': '8'},
      ],
    );
  });
}
