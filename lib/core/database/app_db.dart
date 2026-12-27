import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/category/category_service.dart';
import 'package:nitido/core/database/services/currency/currency_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/database/sql/initial/seed.dart';
import 'package:nitido/core/database/utils/database_enum.dart';
import 'package:nitido/core/database/utils/list_converters.dart';
import 'package:nitido/core/database/utils/reopenable_database.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/budget/budget.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/models/date-utils/periodicity.dart';
import 'package:nitido/core/models/filters/saved_filter.dart';
import 'package:nitido/core/models/goal/goal.dart';
import 'package:nitido/core/models/goal/goal_type.enum.dart';
import 'package:nitido/core/models/debt/debt.dart';
import 'package:nitido/core/models/debt/debt_direction.enum.dart';
import 'package:nitido/core/models/transaction/transaction.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/utils/logger.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

part 'app_db.g.dart';

@DriftDatabase(
  include: {'sql/initial/tables.drift', 'sql/queries/select-full-data.drift'},
)
class AppDB extends _$AppDB {
  AppDB._({
    required this.dbName,
    required this.inMemory,
    required this.logStatements,
  }) : _isTestInstance = false,
       super(openConnection(dbName, logStatements: logStatements));

  /// Constructor for unit/integration tests using an in-memory database.
  /// Bypasses file-based connection and the production migration/seeder logic.
  /// The [_isTestInstance] flag causes [migration] to skip `beforeOpen` hooks
  /// that depend on Flutter bindings (path_provider, asset bundle, etc.).
  AppDB.forTesting(super.executor)
    : dbName = 'test.db',
      inMemory = true,
      logStatements = false,
      _isTestInstance = true;

  static final AppDB instance = AppDB._(
    dbName: 'database.db',
    inMemory: false,
    logStatements: false,
  );

  final String dbName;
  final bool inMemory;
  final bool logStatements;
  final bool _isTestInstance;

  /// Goes up when all the data is replaced, by a backup or by deleting it: what
  /// was working with the old data must not write in the new one.
  int dataGeneration = 0;

  /// Get the path to the DB, that is `xxxx/xxxx/.../filename.db`
  Future<String> get databasePath async =>
      join((await getApplicationDocumentsDirectory()).path, dbName);

  /// Get the path to the copy of the DB made before the last migration
  Future<String> get preMigrationBackupPath async =>
      join((await getApplicationDocumentsDirectory()).path, 'pre_migration.db');

  /// Get the path to the copy of the DB made before the last restored backup
  Future<String> get preRestoreBackupPath async =>
      join((await getApplicationDocumentsDirectory()).path, 'pre_restore.db');

  /// Get the path where a restore keeps the data of before while it replaces
  /// it, once that copy is complete
  Future<String> get completeRestoreCopyPath async =>
      '${await preRestoreBackupPath}.complete';

  /// Get the path of the data of before a restore that could not go back to it:
  /// no restore takes its place, only bringing it back removes it
  Future<String> get keptRestoreCopyPath async =>
      '${await preRestoreBackupPath}.kept';

  /// Version numbers that are permanently skipped in the migration sequence.
  ///
  /// v10 — Introduced by upstream branch `feat/debts` (table `debts` +
  /// `transactions.debtId` FK). That branch was never merged into main.
  /// The gap is **intentional and permanent**. Users skip from v9 → v11
  /// without issue because Nitido never shipped v10.
  ///
  /// IMPORTANT: Any future migration must renumber from v34+ to avoid
  /// accidentally filling this gap and corrupting existing installs.
  static const _kSkippedMigrations = {10};

  Future<void> migrateDB(int from, int to) async {
    Logger.printDebug('Executing migrations from previous version [$from]...');

    await UserSettingService.instance.initializeGlobalStateMap();
    await AppDataService.instance.initializeGlobalStateMap();

    await _backupBeforeMigrating();

    // SQLite ignores this pragma inside a transaction, so the one of the
    // scripts had no effect: with the foreign keys on, dropping a table to
    // rebuild it also deletes the rows of other tables that point to it.
    await customStatement('PRAGMA foreign_keys = OFF');

    try {
      final brokenReferences = await _countBrokenReferences();

      for (var i = from + 1; i <= to; i++) {
        // v10 is permanently skipped — see _kSkippedMigrations comment above.
        if (_kSkippedMigrations.contains(i)) {
          Logger.printDebug('Skipping migration v$i (permanently excluded).');
          continue;
        }

        if (i == 17) await _addMissingAuditData();

        await _migrateToVersion(i, from: from, to: to);
      }

      final newBrokenReferences =
          await _countBrokenReferences() - brokenReferences;

      if (newBrokenReferences > 0) {
        Logger.recordError(
          StateError('$newBrokenReferences new broken references'),
          StackTrace.current,
          reason: 'Migration from v$from to v$to',
        );
      }
    } finally {
      await customStatement('PRAGMA foreign_keys = ON');
    }

    Logger.printDebug('Migration completed!');
  }

  Future<void> _migrateToVersion(
    int version, {
    required int from,
    required int to,
  }) async {
    Logger.printDebug('Migrating database to v$version...');

    try {
      final initialSQL = await rootBundle.loadString(
        'assets/sql/migrations/v$version.sql',
      );

      await transaction(() async {
        // The auto-import service opens the database from another process, and
        // it could be migrating it too. This waits for it, as it needs the
        // write lock, and only then we can trust the version that we read.
        await customStatement(
          'UPDATE appData SET appDataValue = appDataValue '
          "WHERE appDataKey = '${AppDataKey.dbVersion.name}'",
        );

        final currentVersion = await customSelect(
          'SELECT CAST(appDataValue AS INTEGER) AS version FROM appData '
          "WHERE appDataKey = '${AppDataKey.dbVersion.name}'",
        ).map((row) => row.read<int>('version')).getSingle();

        if (currentVersion >= version) return;

        if (version == 30 || version == 32) await _addRateCurrencyColumns();

        for (final sqlStatement in splitSQLStatements(initialSQL)) {
          Logger.printDebug(
            'Running custom statement: ${sqlStatement.substring(0, sqlStatement.length > 30 ? 30 : sqlStatement.length)}...',
          );
          await customStatement(sqlStatement);
        }

        await AppDataService.instance.setItem(
          AppDataKey.dbVersion,
          version.toStringAsFixed(0),
        );
      });
    } catch (e, stack) {
      Logger.recordError(
        e,
        stack,
        reason:
            'Migration v$version failed (from=$from, to=$to). '
            'DB version NOT advanced.',
      );
      rethrow;
    }
  }

  /// Keeps a copy of the database as it was before the last migration. A
  /// migration that fails is rolled back, but this is the only way to recover
  /// the data if one of them succeeds and turns out to be wrong.
  Future<void> _backupBeforeMigrating() async {
    try {
      final backup = File(await preMigrationBackupPath);
      if (await backup.exists()) await backup.delete();

      await customStatement('VACUUM INTO ?', [backup.path]);
    } catch (e, stack) {
      Logger.recordError(e, stack, reason: 'Pre-migration backup failed');
    }
  }

  Future<int> _countBrokenReferences() async =>
      (await customSelect('PRAGMA foreign_key_check').get()).length;

  /// Adds the `users` table and the audit columns of the transactions, that no
  /// migration creates: v17 and v18 expect them, but the databases that come
  /// from Monekin do not have them.
  Future<void> _addMissingAuditData() => transaction(() async {
    await customStatement(
      'CREATE TABLE IF NOT EXISTS users ('
      'id TEXT NOT NULL PRIMARY KEY, email TEXT NOT NULL, displayName TEXT, '
      "role TEXT NOT NULL DEFAULT 'user', createdAt TEXT NOT NULL, "
      'lastLogin TEXT)',
    );

    final columns = await customSelect(
      'PRAGMA table_info(transactions)',
    ).map((row) => row.read<String>('name')).get();

    for (final column in ['createdBy', 'modifiedBy', 'modifiedAt']) {
      if (!columns.contains(column)) {
        await customStatement(
          'ALTER TABLE transactions ADD COLUMN $column TEXT',
        );
      }
    }

    if (!columns.contains('createdAt')) {
      await customStatement(
        "ALTER TABLE transactions ADD COLUMN createdAt TEXT NOT NULL DEFAULT ''",
      );
      await customStatement('UPDATE transactions SET createdAt = date');
    }
  });

  /// SQLite can not add a column only if it is missing
  Future<void> _addRateCurrencyColumns() async {
    for (final table in ['exchangeRates', 'transactions']) {
      final columns = await customSelect(
        'PRAGMA table_info($table)',
      ).map((row) => row.read<String>('name')).get();

      if (!columns.contains('exchangeRateCurrency')) {
        await customStatement(
          'ALTER TABLE $table ADD COLUMN exchangeRateCurrency TEXT',
        );
      }
    }
  }

  Future<bool> _hasUserData() async => (await customSelect(
    'SELECT EXISTS (SELECT 1 FROM accounts) '
    'OR EXISTS (SELECT 1 FROM transactions) AS hasData',
  ).getSingle()).read<bool>('hasData');

  Future<void> _insertInitialData() async {
    Logger.printDebug('Executing seeders... Populating the database...');

    try {
      await transaction(() async {
        // Versions without this transaction could leave some rows behind if the
        // app was closed meanwhile, and then it was not able to start again
        for (final table in <TableInfo>[
          userSettings,
          appData,
          categories,
          currencies,
        ]) {
          await delete(table).go();
        }

        await customStatement(await settingsInitialSeedSQL());
        await customStatement(appDataInitialSeedSQL(schemaVersion));

        await CategoryService.instance.initializeCategories();
        await CurrencyService.instance.initializeCurrencies();

        // The user has not written any of this, so it must not replace what
        // the cloud has
        await customStatement('DELETE FROM syncPending');
      });

      Logger.printDebug('Initial data correctly inserted!');
    } catch (e) {
      Logger.printDebug('ERROR: $e');
      throw Exception(e);
    }
  }

  @override
  int get schemaVersion => 33;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      beforeOpen: (details) async {
        // Test instances skip production hooks that require Flutter bindings
        // (path_provider, rootBundle, singleton services, etc.).
        if (_isTestInstance) return;

        Logger.printDebug(
          'DB found! Version ${details.versionNow} (previous was ${details.versionBefore}). Path to DB -> ${await databasePath}',
        );

        // Drift says that the database is new until this callback ends once
        if (details.wasCreated && !await _hasUserData()) {
          await _insertInitialData();
        }

        await customStatement('PRAGMA foreign_keys = ON');
        await customStatement('PRAGMA journal_mode = WAL;');
        await customStatement('PRAGMA busy_timeout = 5000;');

        final dbVersion = int.parse(
          (await AppDataService.instance
              .getAppDataItem(AppDataKey.dbVersion)
              .first)!,
        );

        if (dbVersion < schemaVersion) {
          await migrateDB(dbVersion, schemaVersion);
        }

        Logger.printDebug('DB Opened!');
      },
      onCreate: (m) async {
        Logger.printDebug('Creating database tables...');

        // Create all tables from `sql/initial/tables.drift`. We have also the schema in SQLite format in the assets folder
        await m.createAll();

        Logger.printDebug('Database tables created!');
      },
      onUpgrade: (m, from, to) {
        // The migration (if applied) is already done when the DB is opened. For instance, we have nothing to do here.
        return Future(() => null);
      },
    );
  }
}

QueryExecutor openConnection(String dbName, {bool logStatements = false}) {
  return ReopenableDatabase(() async {
    // Should be in the same route as the indicated in the databasePath getter of the AppDB class
    final file = File(
      join((await getApplicationDocumentsDirectory()).path, dbName),
    );

    return NativeDatabase.createBackgroundConnection(
      file,
      logStatements: logStatements,
      // A statement that found the database locked would stay open in the cache,
      // holding the data of before: nothing could be written while it is there
      cachePreparedStatements: false,
      setup: (rawDb) => rawDb
        ..execute('PRAGMA busy_timeout = 5000;')
        // Without it, the rows that INSERT OR REPLACE deletes do not fire the
        // triggers, and they would never be deleted from the cloud
        ..execute('PRAGMA recursive_triggers = ON;'),
    );
  });
}

final _triggerStart = RegExp(
  r'^(\s*--[^\n]*\n)*\s*CREATE\s+TRIGGER\s',
  caseSensitive: false,
);
final _triggerEnd = RegExp(r'\sEND$', caseSensitive: false);

/// Splits a string containing multiple SQL statements into a list of individual statements.
///
/// This function takes a string of SQL commands separated by semicolons and
/// splits them into individual statements.
///
/// Example:
/// ```dart
/// String sql = "CREATE TABLE users (id INT); INSERT INTO users (id) VALUES (1);";
/// List<String> statements = splitSQLStatements(sql);
/// Logger.printDebug(statements); // Output: ["CREATE TABLE users (id INT)", "INSERT INTO users (id) VALUES (1)"]
/// ```
///
/// [sqliteStr] - The input string containing multiple SQL statements.
///
/// Returns a list of individual SQL statements.
List<String> splitSQLStatements(String sqliteStr) {
  final statements = <String>[];
  final buffer = StringBuffer();
  var inLineComment = false;
  var inBlockComment = false;
  var inSingleQuote = false;
  var inDoubleQuote = false;

  for (var i = 0; i < sqliteStr.length; i++) {
    final ch = sqliteStr[i];
    final next = i + 1 < sqliteStr.length ? sqliteStr[i + 1] : '';

    if (inLineComment) {
      buffer.write(ch);
      if (ch == '\n') inLineComment = false;
      continue;
    }
    if (inBlockComment) {
      buffer.write(ch);
      if (ch == '*' && next == '/') {
        buffer.write(next);
        i++;
        inBlockComment = false;
      }
      continue;
    }
    if (inSingleQuote) {
      buffer.write(ch);
      if (ch == "'") inSingleQuote = false;
      continue;
    }
    if (inDoubleQuote) {
      buffer.write(ch);
      if (ch == '"') inDoubleQuote = false;
      continue;
    }

    if (ch == '-' && next == '-') {
      inLineComment = true;
      buffer.write(ch);
      continue;
    }
    if (ch == '/' && next == '*') {
      inBlockComment = true;
      buffer.write(ch);
      continue;
    }
    if (ch == "'") {
      inSingleQuote = true;
      buffer.write(ch);
      continue;
    }
    if (ch == '"') {
      inDoubleQuote = true;
      buffer.write(ch);
      continue;
    }

    if (ch == ';') {
      final stmt = buffer.toString().trim();

      // The statements inside of a trigger also end with a semicolon
      if (_triggerStart.hasMatch(stmt) && !_triggerEnd.hasMatch(stmt)) {
        buffer.write(ch);
        continue;
      }

      if (stmt.isNotEmpty) statements.add(stmt);
      buffer.clear();
      continue;
    }

    buffer.write(ch);
  }

  final tail = buffer.toString().trim();
  if (tail.isNotEmpty) statements.add(tail);
  return statements;
}
