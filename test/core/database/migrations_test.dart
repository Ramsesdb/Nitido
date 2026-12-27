import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/database/services/debts/debt_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../support/file_picker.dart';

/// Drift removes the comments and the spaces that are not needed.
String _withoutSpaces(String sql) => sql
    .replaceAll('IF NOT EXISTS sync_', 'sync_')
    .replaceAll(RegExp(r'\s'), '')
    .replaceAll(RegExp(r';$'), '');

/// Runs the real migrations of the app, by restoring databases of older
/// versions (they are migrated in the same way when the app is updated).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempRoot;
  final db = AppDB.instance;

  setUpAll(() async {
    tempRoot = await Directory.systemTemp.createTemp('nitido_migrations_test_');
    // The restore asks the synchronization whether the backup is an older one
    SharedPreferences.setMockInitialValues({});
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
    selectFile(backup.path);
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

  // The sample databases are of Monekin, that did not have it
  const bolivar =
      'INSERT INTO currencies '
      '(code, symbol, name, decimalPlaces, isDefault, type) '
      "VALUES ('VES', 'Bs', 'Bolivar', 2, 1, 0)";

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
        'triggers': {
          for (final trigger in await read(
            "SELECT name, sql FROM sqlite_master WHERE type = 'trigger'",
          ))
            trigger['name']: _withoutSpaces(trigger['sql']! as String),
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

  test('adds the columns that a development build of the v31 lacks', () async {
    final backup = await sample(from: 8, to: 29, changes: {16: auditData});

    // The first version of v30 did not add them
    final database = sqlite3.open(backup.path);
    const tables = ['exchangeRates', 'transactions'];
    for (final version in [30, 31]) {
      for (final table in version == 30 ? tables : const <String>[]) {
        database.execute(
          'ALTER TABLE $table ADD COLUMN exchangeRateCurrency TEXT',
        );
      }
      splitSQLStatements(
        File('assets/sql/migrations/v$version.sql').readAsStringSync(),
      ).forEach(database.execute);
      for (final table in version == 30 ? tables : const <String>[]) {
        database.execute('ALTER TABLE $table DROP COLUMN exchangeRateCurrency');
      }
    }
    database.execute(
      "UPDATE appData SET appDataValue = '31' WHERE appDataKey = 'dbVersion'",
    );
    database.dispose();

    await restore(backup);

    for (final table in tables) {
      expect(
        (await select('PRAGMA table_info($table)')).map((e) => e['name']),
        contains('exchangeRateCurrency'),
        reason: table,
      );
    }
    expect(await db.select(db.transactions).get(), isNotEmpty);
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

  test('keeps the inbox when it starts to admit what an AI writes', () async {
    // A real database of the v32, with proposals of every kind
    String row(String id, String status, {String? ref, String type = 'E'}) =>
        'INSERT INTO pendingImports (id, accountId, amount, currencyId, date, '
        'type, counterpartyName, bankRef, rawText, channel, sender, confidence, '
        'proposedCategoryId, status, createdTransactionId, createdAt, '
        'receivingAccountId, valueInDestiny) SELECT '
        "'$id', accountID, 12.5, 'VES', date, '$type', 'Kiosk', "
        "${ref == null ? 'NULL' : "'$ref'"}, 'text $id', 'notification', "
        "'bank', 0.9, (SELECT id FROM categories LIMIT 1), '$status', "
        "CASE '$status' WHEN 'confirmed' THEN id END, '2026-06-01 10:00:00', "
        "CASE '$type' WHEN 'T' THEN accountID END, "
        "CASE '$type' WHEN 'T' THEN 3.25 END "
        'FROM transactions ORDER BY id LIMIT 1';

    final backup = await sample(
      from: 8,
      to: 32,
      changes: {
        16: auditData,
        // The app adds them before running the v30
        29: [
          for (final table in ['exchangeRates', 'transactions'])
            'ALTER TABLE $table ADD COLUMN exchangeRateCurrency TEXT',
        ],
        32: [
          row('pending', 'pending', ref: '1'),
          row('confirmed', 'confirmed', ref: '2'),
          row('rejected', 'rejected'),
          row('duplicate', 'duplicate', ref: '3', type: 'T'),
        ],
      },
    );

    const all = 'SELECT * FROM pendingImports ORDER BY id';
    final original = sqlite3.open(backup.path);
    final before = original.select(all).map(Map.of).toList();
    original.dispose();
    expect(before, hasLength(4));

    await restore(backup);

    expect(await select(all), before);
    expect(await select('PRAGMA foreign_key_check'), isEmpty);

    // What the AI writes is admitted, and only once
    String insert(String id, String channel, String ref) =>
        'INSERT INTO pendingImports (id, accountId, amount, currencyId, date, '
        "type, rawText, channel, bankRef) SELECT '$id', accountID, 1, 'USD', "
        "date, 'E', '', '$channel', '$ref' "
        'FROM transactions ORDER BY id LIMIT 1';

    for (final (i, channel) in ['ai', 'voice', 'receiptImage'].indexed) {
      await db.customStatement(insert(channel, channel, 'new$i'));
    }
    await expectLater(
      db.customStatement(insert('again', 'ai', 'new0')),
      throwsA(anything),
    );
    await expectLater(
      db.customStatement(insert('other', 'email', 'x')),
      throwsA(anything),
    );
  });

  test('only adds the table of the balance corrections', () async {
    // A real database of the v33, with money in its accounts
    final backup = await sample(
      from: 8,
      to: 33,
      changes: {
        16: auditData,
        // The app adds them before running the v30
        29: [
          for (final table in ['exchangeRates', 'transactions'])
            'ALTER TABLE $table ADD COLUMN exchangeRateCurrency TEXT',
        ],
      },
    );

    const balances =
        'SELECT a.id, a.iniValue + COALESCE((SELECT SUM(t.value) FROM '
        'transactions t WHERE t.accountID = a.id), 0) AS balance '
        'FROM accounts a ORDER BY a.id';
    final original = sqlite3.open(backup.path);
    final before = original.select(balances).map(Map.of).toList();
    original.dispose();
    expect(before, isNotEmpty);

    await restore(backup);

    expect(await select(balances), before);
    expect(await select('SELECT * FROM balanceCorrections'), isEmpty);
    expect(await select('PRAGMA foreign_key_check'), isEmpty);
  });

  group('guesses the currency mode', () {
    Future<Map<Object?, Object?>> migrate(Map<String, String> settings) async {
      await restore(
        await sample(
          from: 8,
          to: 27,
          changes: {
            16: auditData,
            27: [
              "DELETE FROM userSettings WHERE settingKey IN ('preferredCurrency', "
                  "'preferredRateSource', 'currencyMode', 'secondaryCurrency')",
              for (final MapEntry(:key, :value) in settings.entries)
                "INSERT INTO userSettings VALUES ('$key', '$value')",
            ],
          },
        ),
      );

      return {
        for (final row in await select(
          'SELECT settingKey, settingValue FROM userSettings '
          "WHERE settingKey IN ('currencyMode', 'secondaryCurrency')",
        ))
          row['settingKey']: row['settingValue'],
      };
    }

    for (final (settings, mode, secondaryCurrency) in [
      (<String, String>{}, 'dual', 'VES'),
      (
        {'preferredCurrency': 'USD', 'preferredRateSource': 'bcv'},
        'dual',
        'VES',
      ),
      ({'preferredCurrency': 'USD'}, 'single_usd', null),
      ({'preferredCurrency': 'VES'}, 'single_bs', null),
      ({'preferredCurrency': 'EUR'}, 'single_other', null),
      // The user has already chosen it
      (
        {'preferredCurrency': 'USD', 'currencyMode': 'single_bs'},
        'single_bs',
        null,
      ),
    ]) {
      test('of $settings', () async {
        expect(await migrate(settings), {
          'currencyMode': mode,
          'secondaryCurrency': secondaryCurrency,
        });
      });
    }
  });

  test('unifies the names of the sources of the rates', () async {
    await restore(
      await sample(
        from: 8,
        to: 27,
        changes: {
          16: auditData,
          27: [
            'DELETE FROM exchangeRates',
            for (final (i, source) in ['BCV', 'paralelo', 'auto'].indexed) ...[
              'INSERT INTO exchangeRates '
                  '(id, date, currencyCode, exchangeRate, source) '
                  "VALUES ('$i', '2026-06-01', 'EUR', 1.2, '$source')",
              'UPDATE transactions '
                  "SET exchangeRateSource = '${source.toLowerCase()}' "
                  'WHERE id = (SELECT id FROM transactions '
                  'ORDER BY id LIMIT 1 OFFSET $i)',
            ],
          ],
        },
      ),
    );

    expect(
      (await db.select(db.exchangeRates).get()).map((e) => e.source),
      unorderedEquals(['bcv', 'paralelo', 'auto']),
    );
    expect(
      (await select(
        'SELECT exchangeRateSource FROM transactions '
        'WHERE exchangeRateSource IS NOT NULL ORDER BY id',
      )).map((row) => row['exchangeRateSource']),
      ['bcv', 'paralelo', 'auto_frankfurter'],
    );
  });

  group('converts the exchange rates to dollars', () {
    const june1 = '2026-06-01T13:00:00.000000Z';
    const june9 = '2026-06-09T13:00:00.000000 -04:00';

    /// Migrates a database with only some [rates], given as currency, source,
    /// date and value. The result says how many units a dollar buys. The ones
    /// that could not be converted keep their value, and say in which currency
    /// it is.
    Future<Map<String, double>> convert({
      required String? preferredCurrency,
      required List<(String, String?, String, double)> rates,
    }) async {
      await restore(
        await sample(
          from: 8,
          to: 29,
          changes: {
            16: auditData,
            29: [
              bolivar,
              'DELETE FROM exchangeRates',
              "DELETE FROM userSettings WHERE settingKey = 'preferredCurrency'",
              if (preferredCurrency != null)
                "INSERT INTO userSettings VALUES ('preferredCurrency', '$preferredCurrency')",
              for (final (i, (currency, source, date, value)) in rates.indexed)
                'INSERT INTO exchangeRates '
                    '(id, date, currencyCode, exchangeRate, source) VALUES '
                    "('$i', '$date', '$currency', $value, "
                    "${source == null ? 'NULL' : "'$source'"})",
            ],
          },
        ),
      );

      return {
        for (final rate in await db.select(db.exchangeRates).get())
          if (rate.exchangeRateCurrency case final currency?)
            '${rate.currencyCode} ${rate.source} ${rate.date.toUtc().day} '
                    'in $currency':
                rate.exchangeRate
          else
            '${rate.currencyCode} ${rate.source} ${rate.date.toUtc().day}':
                double.parse((1 / rate.exchangeRate).toStringAsFixed(4)),
      };
    }

    for (final preferredCurrency in ['USD', 'DUAL', null]) {
      test('when the preferred one was $preferredCurrency', () async {
        expect(
          await convert(
            preferredCurrency: preferredCurrency,
            rates: [
              ('VES', 'bcv', june1, 1 / 500),
              ('VES', 'paralelo', june1, 1 / 600),
              // Upside down
              ('VES', 'bcv', june9, 520),
              ('EUR', 'bcv', june1, 1.25),
              // In bolivars
              ('EUR', 'paralelo', june9, 750),
              ('EUR', 'bcv', june9, 650),
              ('COP', 'manual', june1, 1 / 4000),
              ('USD', 'bcv', june1, 500),
              ('GBP', null, june1, 0),
            ],
          ),
          {
            'VES bcv 1': 500,
            'VES paralelo 1': 600,
            'VES bcv 9': 520,
            'EUR bcv 1': 0.8,
            // There is only the rate of the other market on that day
            'EUR paralelo 9': double.parse((520 / 750).toStringAsFixed(4)),
            'EUR bcv 9': 0.8,
            'COP manual 1': 4000,
          },
        );

        expect(
          (await select(
            'SELECT settingValue FROM userSettings '
            "WHERE settingKey = 'preferredCurrency'",
          )).map((row) => row['settingValue']),
          [if (preferredCurrency != null) 'USD'],
        );
      });
    }

    test('when it was VES', () async {
      expect(
        await convert(
          preferredCurrency: 'VES',
          rates: [
            ('USD', 'bcv', june1, 500),
            ('USD', 'paralelo', june1, 600),
            ('USD', 'manual', june9, 550),
            ('EUR', 'bcv', june1, 625),
            ('EUR', 'paralelo', june1, 750),
            ('COP', 'manual', june1, 0.125),
            // From when the dollar was the preferred one
            ('VES', 'bcv', june9, 1 / 520),
            ('EUR', 'bcv', june9, 1.25),
          ],
        ),
        {
          'VES bcv 1': 500,
          'VES paralelo 1': 600,
          'VES manual 9': 550,
          'EUR bcv 1': 0.8,
          'EUR paralelo 1': 0.8,
          'COP manual 1': 4000,
          'VES bcv 9': 520,
          'EUR bcv 9': 0.8,
        },
      );
    });

    test('when it was VES and there is not any rate of the dollar', () async {
      expect(
        await convert(
          preferredCurrency: 'VES',
          rates: [
            ('EUR', 'bcv', june1, 625),
            ('COP', null, june1, 0.125),
            ('EUR', 'bcv', june9, 1.25),
          ],
        ),
        {'EUR bcv 1 in VES': 625, 'COP null 1 in VES': 0.125, 'EUR bcv 9': 0.8},
      );
    });

    test('when it was VES keeps the ones that were in dollars', () async {
      const may2 = '2026-05-02T13:00:00.000000Z';
      const june5 = '2026-06-05T13:00:00.000000Z';

      expect(
        await convert(
          preferredCurrency: 'VES',
          rates: [
            // While the dollar was the preferred one
            ('VES', 'bcv', may2, 1 / 500),
            ('GBP', 'auto_frankfurter', may2, 1.25),
            ('COP', 'manual', may2, 0.00025),
            // Since the bolivar is
            ('USD', 'bcv', june1, 500),
            ('USD', 'auto_frankfurter', june1, 0.86),
            ('GBP', 'auto_frankfurter', june1, 1.6),
            ('COP', null, june5, 0.125),
            // Typed the same day as a rate of the dollar in bolivars
            ('MXN', 'manual', june1, 25),
          ],
        ),
        {
          'VES bcv 2': 500,
          'VES bcv 1': 500,
          'GBP auto_frankfurter 2': 0.8,
          // The internet never gave prices in bolivars
          'GBP auto_frankfurter 1': 0.625,
          'COP manual 2': 4000,
          'COP null 5': 4000,
          'MXN manual 1': 20,
        },
      );
    });

    test('when it was other one', () async {
      expect(
        await convert(
          preferredCurrency: 'EUR',
          rates: [
            ('USD', 'manual', june1, 0.8),
            ('GBP', 'auto_frankfurter', june1, 1.2),
            ('VES', 'manual', june1, 0.0016),
            ('VES', 'bcv', june1, 1 / 510),
          ],
        ),
        {
          'EUR manual 1': 0.8,
          'GBP auto_frankfurter 1': double.parse(
            (0.8 / 1.2).toStringAsFixed(4),
          ),
          'VES manual 1': 500,
          'VES bcv 1': 510,
        },
      );
    });

    test('when it was other one without any rate of the dollar', () async {
      expect(
        await convert(
          preferredCurrency: 'EUR',
          rates: [
            ('GBP', 'auto_frankfurter', june1, 1.2),
            ('VES', 'bcv', june1, 1 / 510),
            ('EUR', 'auto_frankfurter', june1, 1.25),
          ],
        ),
        {
          'VES bcv 1': 510,
          'EUR auto_frankfurter 1': 0.8,
          'GBP auto_frankfurter 1 in EUR': 1.2,
        },
      );
    });
  });

  group('the transactions of the previous versions', () {
    String account(String id, String currency) =>
        'INSERT INTO accounts (id, name, iniValue, date, type, iconId, '
        "displayOrder, currencyId) VALUES ('$id', '$id', 0, '2020-01-01', "
        "'normal', 'wallet', 1, '$currency')";

    String expense(
      String id,
      String account, {
      double value = -100,
      double? rate,
      String? source,
      String? debt,
    }) =>
        'INSERT INTO transactions (id, date, accountID, value, type, '
        'categoryID, exchangeRateApplied, exchangeRateSource, debtId) VALUES '
        "('$id', '2026-06-10T09:30:00.000Z', '$account', $value, 'E', "
        '(SELECT id FROM categories LIMIT 1), $rate, '
        '${source == null ? 'NULL' : "'$source'"}, '
        '${debt == null ? 'NULL' : "'$debt'"})';

    Future<void> migrate(String preferredCurrency, List<String> rows) async {
      await restore(
        await sample(
          from: 8,
          to: 29,
          changes: {
            16: auditData,
            29: [
              bolivar,
              'DELETE FROM transactions',
              'DELETE FROM exchangeRates',
              'INSERT OR REPLACE INTO userSettings VALUES '
                  "('preferredCurrency', '$preferredCurrency')",
              account('usd', 'USD'),
              account('eur', 'EUR'),
              account('ves', 'VES'),
              ...rows,
            ],
          },
        ),
      );
      await UserSettingService.instance.initializeGlobalStateMap();
    }

    final rows = [
      expense('ves downloaded', 'ves', rate: 0.002, source: 'bcv'),
      expense('ves typed upside down', 'ves', rate: 500, source: 'manual'),
      expense('usd downloaded', 'usd', rate: 0.002, source: 'bcv'),
      expense('usd older version', 'usd', rate: 500),
      expense('eur downloaded', 'eur', rate: 0.002, source: 'bcv'),
      expense('eur typed in bolivars', 'eur', rate: 0.0018, source: 'manual'),
      expense('eur typed in dollars', 'eur', rate: 1.25, source: 'manual'),
    ];

    for (final (preferredCurrency, expected) in [
      (
        'USD',
        {
          'ves downloaded': (0.002, 'USD'),
          'ves typed upside down': (0.002, 'USD'),
          // Saved while the bolivar was preferred
          'usd downloaded': (500, 'VES'),
          'usd older version': (500, 'VES'),
          // The price of the dollar says nothing about the euro
          'eur downloaded': (0.002, null),
          'eur typed in bolivars': (555.5556, 'VES'),
          'eur typed in dollars': (1.25, null),
        },
      ),
      (
        'VES',
        {
          'ves downloaded': (0.002, 'USD'),
          'ves typed upside down': (0.002, 'USD'),
          'usd downloaded': (500, 'VES'),
          'usd older version': (500, 'VES'),
          'eur downloaded': (0.002, null),
          'eur typed in bolivars': (555.5556, 'VES'),
          'eur typed in dollars': (1.25, null),
        },
      ),
      (
        'EUR',
        {
          'ves downloaded': (0.002, 'EUR'),
          'ves typed upside down': (0.002, 'EUR'),
          // Then the downloaded price was the one of the euro
          'usd downloaded': (0.002, null),
          'usd older version': (500, 'VES'),
          'eur downloaded': (0.002, null),
          'eur typed in bolivars': (555.5556, 'VES'),
          'eur typed in dollars': (1.25, null),
        },
      ),
    ]) {
      test(
        'get the currency of their rate, preferring $preferredCurrency',
        () async {
          await migrate(preferredCurrency, rows);

          expect({
            for (final row in await db.select(db.transactions).get())
              row.id: (
                double.parse(row.exchangeRateApplied!.toStringAsFixed(4)),
                row.exchangeRateCurrency,
              ),
          }, expected);
        },
      );
    }

    String debt(String id, String currency, double amount) =>
        'INSERT INTO debts (id, name, type, iconId, currencyId, '
        "initialAmount, startDate) VALUES ('$id', '$id', 1, 'wallet', "
        "'$currency', $amount, '2026-01-01')";

    String rate(String currency, double value, {String source = 'bcv'}) =>
        'INSERT INTO exchangeRates (id, date, currencyCode, exchangeRate, '
        "source) VALUES ('$currency $source', '2026-06-01T09:00:00.000Z', "
        "'$currency', $value, '$source')";

    Future<double> remaining(String id) async {
      final debt = (await DebtService.instance.getDebtById(id).first)!;
      return DebtService.instance.getDebtRemainingAmount(debt).first;
    }

    test('count in a debt in dollars what was paid in euros', () async {
      await migrate('USD', [
        rate('VES', 0.002),
        rate('EUR', 1.12),
        debt('loan', 'USD', 500),
        expense('paid', 'eur', rate: 0.002, source: 'bcv', debt: 'loan'),
      ]);

      expect(await remaining('loan'), closeTo(388, 1e-6));
    });

    test('count in a debt in bolivars what was paid in dollars', () async {
      // With the bolivar preferred, the previous version saved 1/500
      await migrate('VES', [
        rate('USD', 500),
        debt('rent', 'VES', 100000),
        expense('paid', 'usd', rate: 0.002, source: 'bcv', debt: 'rent'),
      ]);

      expect(await remaining('rent'), closeTo(50000, 1e-6));
    });
  });

  test('repairs the amounts and the rates of the transactions', () async {
    String account(String id, String currency) =>
        'INSERT INTO accounts (id, name, iniValue, date, type, iconId, '
        "displayOrder, currencyId) VALUES ('$id', '$id', 0, '2020-01-01', "
        "'normal', 'wallet', 1, '$currency')";

    String transaction(
      String id, {
      required double value,
      required String account,
      String? to,
      double? received,
      double? rate,
      String? source,
    }) =>
        'INSERT INTO transactions (id, date, accountID, value, type, '
        'categoryID, receivingAccountID, valueInDestiny, exchangeRateApplied, '
        "exchangeRateSource) VALUES ('$id', '2026-06-01', '$account', $value, "
        "'${to != null
            ? 'T'
            : value < 0
            ? 'E'
            : 'I'}', "
        "${to != null ? 'NULL' : '(SELECT id FROM categories LIMIT 1)'}, "
        "${to == null ? 'NULL' : "'$to'"}, $received, $rate, "
        "${source == null ? 'NULL' : "'$source'"})";

    await restore(
      await sample(
        from: 8,
        to: 29,
        changes: {
          16: auditData,
          29: [
            bolivar,
            'DELETE FROM transactions',
            "INSERT OR REPLACE INTO userSettings VALUES ('preferredCurrency', 'USD')",
            account('usd', 'USD'),
            account('usd2', 'USD'),
            account('ves', 'VES'),
            // Created by the assistant
            transaction(
              'assistant',
              value: -10,
              account: 'usd',
              to: 'usd2',
              received: 10,
              rate: 1,
              source: 'manual',
            ),
            transaction(
              'upside down',
              value: 100,
              account: 'usd',
              to: 'ves',
              received: 50000,
              rate: 0.002,
              source: 'bcv',
            ),
            transaction(
              'without the amount received',
              value: 7,
              account: 'usd',
              to: 'ves',
            ),
            transaction(
              'same currency',
              value: 5,
              account: 'usd',
              to: 'usd2',
              rate: 500,
              source: 'bcv',
            ),
            transaction('expense', value: -500, account: 'ves', rate: 500),
            transaction('income', value: 500, account: 'ves', rate: 0.002),
            transaction('dollars', value: 5, account: 'usd'),
          ],
        },
      ),
    );

    expect(
      {
        for (final transaction in await db.select(db.transactions).get())
          transaction.id: (
            transaction.value,
            transaction.valueInDestiny,
            transaction.exchangeRateApplied,
            transaction.exchangeRateSource,
          ),
      },
      {
        'assistant': (10, 10, null, null),
        'upside down': (100, 50000, 500, 'bcv'),
        'without the amount received': (7, 7, 1, null),
        'same currency': (5, null, null, null),
        'expense': (-500, null, 0.002, null),
        'income': (500, null, 0.002, null),
        'dollars': (5, null, null, null),
      },
    );
  });

  test('links each tag only once to a transaction', () async {
    await restore(
      await sample(
        from: 8,
        to: 29,
        changes: {
          16: auditData,
          29: [
            ...tagEverything,
            "INSERT INTO transactionTags SELECT id, 't' FROM transactions",
          ],
        },
      ),
    );

    final transactions = await db.select(db.transactions).get();
    final tags = await db.select(db.transactionTags).get();
    expect(
      tags.map((e) => e.transactionID),
      unorderedEquals(transactions.map((e) => e.id)),
    );
  });

  for (final hasDownloaded in [false, true]) {
    test(
      'prepares the sync of a phone that ${hasDownloaded ? 'downloaded '
                'from' : 'never downloaded from'} the cloud',
      () async {
        await restore(
          await sample(
            from: 8,
            to: 29,
            changes: {
              16: auditData,
              29: [
                if (hasDownloaded)
                  "INSERT OR REPLACE INTO appData VALUES ('lastPullAt', '1000')",
              ],
            },
          ),
        );

        final pending = {
          for (final row in await db.select(db.syncPending).get())
            if (row.collection == 'transactions') row.docId,
        };
        final transactions = await db.select(db.transactions).get();
        expect(transactions, isNotEmpty);
        // If it has downloaded once, the first sync compares the documents
        expect(
          pending,
          hasDownloaded ? isEmpty : {for (final row in transactions) row.id},
        );

        final owner = await db
            .customSelect(
              "SELECT appDataValue FROM appData WHERE appDataKey = 'syncOwner'",
            )
            .getSingle();
        expect(owner.read<String>('appDataValue'), '?');
      },
    );
  }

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
