import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/database/backup/csv_import_service.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/models/date-utils/periodicity.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../../../support/app_database.dart';

void main() {
  useAppDatabase();
  setUp(() => db.delete(db.tags).go());

  final backup = BackupDatabaseService();

  Future<CategoryInDB> category(String id) =>
      (db.select(db.categories)..where((row) => row.id.equals(id))).getSingle();

  Future<CsvImportResult> import(
    String csv, {
    String decimalSeparator = '.',
    String dateFormat = 'yyyy-MM-dd',
    AccountInDB? defaultAccount,
    bool? skipPossibleDuplicates,
  }) async {
    final rows = await backup.processCsv(csv);

    return CsvImportService().importRows(
      rows,
      columns: CsvColumns.fromHeaders(rows.first),
      decimalSeparator: decimalSeparator,
      dateFormat: dateFormat,
      defaultCategory: await category('category'),
      defaultAccount: defaultAccount,
      skipPossibleDuplicates: skipPossibleDuplicates,
    );
  }

  Future<String> export() async => backup.createCsvFromTransactions(
    await TransactionService.instance.getTransactions().first,
  );

  Future<List<TransactionInDB>> transactions() =>
      db.select(db.transactions).get();
  Future<List<AccountInDB>> accounts() => db.select(db.accounts).get();

  group('reading', () {
    const expected = [
      ['ID', 'Monto', 'Nota'],
      ['1', '-25.50', 'Pan'],
      ['2', '007', 'Leche'],
      ['3', '01020123456789012345', "McDonald's"],
    ];

    for (final separator in [',', ';', '\t', '|']) {
      for (final eol in ['\n', '\r\n', '\r']) {
        test('${jsonEncode(separator)} and ${jsonEncode(eol)}', () async {
          String join(String Function(String cell) format) =>
              expected.map((row) => row.map(format).join(separator)).join(eol);

          expect(await backup.processCsv(join((cell) => cell)), expected);
          expect(
            await backup.processCsv('\uFEFF${join((cell) => '"$cell"')}$eol'),
            expected,
          );
        });
      }
    }

    test('one quoted cell does not swallow the next rows', () async {
      expect(await backup.processCsv('A,B\r\n1,"x, y"\r\n2,z\r\n3,w\r\n'), [
        ['A', 'B'],
        ['1', 'x, y'],
        ['2', 'z'],
        ['3', 'w'],
      ]);
    });

    test('a quote that is not closed is an error', () async {
      await expectLater(
        backup.processCsv('A,B\n1,"x\n2,y\n3,z\n'),
        throwsA(anything),
      );
    });

    test('short and blank rows', () async {
      expect(await backup.processCsv('A;"B; C"\n1\n;\n\n2;3\n'), [
        ['A', 'B; C'],
        ['1', ''],
        ['2', '3'],
      ]);
    });

    // The amount would be other
    for (final row in [
      '2026-01-05,-1,234.56,Alquiler',
      '2026-01-05,-1,234.56,',
      '2026-01-05,-3,50,Pan',
    ]) {
      test('more columns than the header: $row', () async {
        await expectLater(
          backup.processCsv('Fecha,Monto,Nota\n2026-01-04,-1,x\n$row'),
          throwsA(
            isFormatException.having(
              (error) => error.message,
              'message',
              t.backup.import.manual_import.errors.columns(row: 3),
            ),
          ),
        );
      });
    }

    test('lines that end with a separator', () async {
      expect(await backup.processCsv('A;B\n1;2,5;\n3;4;;\n'), [
        ['A', 'B'],
        ['1', '2,5'],
        ['3', '4'],
      ]);
      await expectLater(
        backup.processCsv('A;B\n1;2;x\n'),
        throwsFormatException,
      );
    });

    test('files that are not UTF-8', () async {
      final folder = await Directory.systemTemp.createTemp('nitido_csv_');
      addTearDown(() => folder.delete(recursive: true));
      final file = File('${folder.path}/file.csv');

      for (final encoding in [utf8, latin1]) {
        await file.writeAsString('Descripción;Año', encoding: encoding);
        expect(await backup.readTextFile(file), 'Descripción;Año');
      }
    });
  });

  group('amounts', () {
    for (final (text, separator, expected) in <(String, String, double?)>[
      ('1234.5', '.', 1234.5),
      ('1,234.56', '.', 1234.56),
      ('1.234.567,8', ',', 1234567.8),
      ('-1.234', ',', -1234),
      ('-1.234', '.', -1.234),
      ('Bs. 3.650,00', ',', 3650),
      ('-\$ 20.00', '.', -20),
      ('20,00 USD', ',', 20),
      ('(20.00)', '.', -20),
      ('20.00-', '.', -20),
      ('\u22125', '.', -5),
      ('+5', '.', 5),
      ('.5', '.', 0.5),
      ('1 234,5', ',', 1234.5),
      ('1.50', ',', null),
      ('1,2,3', '.', null),
      ('2026-01-02', '.', null),
      ('1.5E+3', '.', null),
      ('(5', '.', null),
      ('NaN', '.', null),
      ('', '.', null),
      ('no es 5', '.', null),
    ]) {
      test('"$text" with "$separator"', () {
        expect(CsvImportService.parseAmount(text, separator), expected);
      });
    }

    for (final (amounts, expected) in [
      (['10', '-5'], '.'),
      (['1.234', '12,5'], ','),
      (['1.234', '1,234.00'], '.'),
      (['1.234.567'], ','),
      (['0,125'], ','),
      (['1234,567'], ','),
      (['1.234', '3.650'], null),
      (['1,50', '1.50'], null),
    ]) {
      test('the decimal separator of $amounts', () {
        expect(CsvImportService.detectDecimalSeparator(amounts), expected);
      });
    }
  });

  test('date formats', () {
    String? detect(List<String> dates) =>
        CsvImportService.detectDateFormat(dates);

    expect(detect(['2026-03-15 10:30:00']), 'yyyy-MM-dd HH:mm:ss');
    expect(detect(['01/02/2026', '15/02/2026']), 'dd/MM/yyyy');
    expect(detect(['01/02/2026', '02/15/2026']), 'MM/dd/yyyy');
    expect(detect(['01/02/26']), 'dd/MM/yy');
    expect(detect(['yesterday']), isNull);
    expect(detect(['2026-01-05 10:00:00.000']), 'yyyy-MM-dd HH:mm:ss');
    expect(detect(['2026-01-05T10:00:00Z']), "yyyy-MM-dd'T'HH:mm:ss");
    expect(detect(['2026-13-05T10:00:00Z']), isNull);
  });

  test('dates with milliseconds or a time zone', () async {
    await import(
      'Fecha,Monto\n2026-01-05 10:00:00.250,1\n2026-01-05 10:00:00,2\n'
      '2026-01-05 10:00:00Z,3\n2026-01-05 10:00:00.000-04:00,4',
      dateFormat: 'yyyy-MM-dd HH:mm:ss',
    );

    expect(
      {for (final item in await transactions()) item.value: item.date},
      {
        1: DateTime(2026, 1, 5, 10),
        2: DateTime(2026, 1, 5, 10),
        3: DateTime.utc(2026, 1, 5, 10).toLocal(),
        4: DateTime.utc(2026, 1, 5, 14).toLocal(),
      },
    );
  });

  test('the names of the columns of the banks', () {
    CsvColumns columns(String headers) =>
        CsvColumns.fromHeaders(headers.split(','));

    final bank = columns('Fecha,Referencia,Descripción,Monto');
    expect((bank.title, bank.notes), (2, 1));

    final other = columns('Título,Concepto,Nota');
    expect((other.title, other.notes), (0, 2));

    final single = columns('Fecha,Concepto');
    expect((single.title, single.notes), (1, null));
  });

  group('round trip', () {
    setUp(() async {
      await addAccount('Zelle');
      await addAccount('Banesco', currency: 'VES');
      await addAccount('Binance', currency: 'BTC');

      final date = DateTime(2026, 3, 15, 10, 30, 20);
      await addTransaction('income', 1500, account: 'Zelle', date: date);
      await addTransaction('expense', -25.5, account: 'Zelle', date: date);
      // The same twice, as two coffees
      await addTransaction('expense2', -25.5, account: 'Zelle', date: date);
      await addTransaction('crypto', -0.00123, account: 'Binance', date: date);
      await addTransaction(
        'transfer',
        100,
        account: 'Zelle',
        to: 'Banesco',
        valueInDestiny: 50000,
        date: date,
      );
      await addTransaction(
        'voided',
        -5,
        account: 'Zelle',
        date: date,
        status: TransactionStatus.voided,
      );
      await addTransaction(
        'rule',
        -9,
        account: 'Zelle',
        date: DateTime(2026, 4),
        repeatEach: Periodicity.month,
      );

      // A refund: an expense that gives money back
      await db
          .into(db.transactions)
          .insert(
            (await transactions())
                .singleWhere((item) => item.id == 'expense')
                .copyWith(
                  id: 'refund',
                  value: 20,
                  categoryID: const Value('C10_1'),
                  title: const Value('Con "comillas"; y más'),
                  notes: const Value('Dos\nlíneas'),
                ),
          );
      await db
          .into(db.tags)
          .insert(
            const TagInDB(
              id: 'tag',
              name: 'viaje',
              color: 'ff0000',
              displayOrder: 1,
            ),
          );
      await db
          .into(db.transactionTags)
          .insert(const TransactionTag(transactionID: 'refund', tagID: 'tag'));
    });

    test('the amounts of each account are the ones of its balance', () async {
      final rows = await backup.processCsv(await export());
      final active = rows
          .skip(1)
          .where((row) => !['Anulada', 'Recurrente'].contains(row[8]));

      double total(String account) => active
          .where((row) => row[6] == account)
          .map((row) => double.parse(row[4]))
          .sum;

      expect(total('Zelle'), 1500 - 25.5 * 2 + 20 - 100);
      expect(total('Banesco'), 50000);
      expect(total('Binance'), closeTo(-0.00123, 1e-9));
    });

    test('importing the own file does not repeat anything', () async {
      final before = await transactions();
      final result = await import(
        await export(),
        dateFormat: BackupDatabaseService.csvDateFormat,
      );

      expect(result.imported, 0);
      expect(result.duplicates, before.length);
      expect(await transactions(), before);
    });

    test('everything comes back in an empty device', () async {
      final before = await transactions();
      final csv = await export();

      await db.delete(db.accounts).go();
      await db.delete(db.tags).go();
      expect(await transactions(), isEmpty);

      final result = await import(
        csv,
        dateFormat: BackupDatabaseService.csvDateFormat,
      );
      expect(result.imported, before.length);
      expect(result.skippedTransferRows, 0);

      final names = {for (final item in await accounts()) item.id: item};
      expect(
        {for (final item in names.values) item.name: item.currencyId},
        {'Zelle': 'USD', 'Banesco': 'VES', 'Binance': 'BTC'},
      );
      expect(names.values.map((item) => item.date).toSet(), {
        DateTime(2026, 3, 15, 10, 30),
      });

      String describe(TransactionInDB item, String Function(String) name) => [
        item.date.copyWith(second: 0),
        item.type,
        item.value,
        item.valueInDestiny,
        name(item.accountID),
        if (item.receivingAccountID != null) name(item.receivingAccountID!),
        item.categoryID,
        item.title,
        item.notes,
        item.intervalEach == null ? item.status : TransactionStatus.pending,
      ].join(' | ');

      final after = await transactions();
      // The recurrent rule comes back as its next payment, still not paid
      expect(
        after.map((item) => describe(item, (id) => names[id]!.name)),
        unorderedEquals(before.map((item) => describe(item, (id) => id))),
      );

      final refund = after.singleWhere((item) => item.value == 20);
      expect(refund.type, TransactionType.expense);
      final links = await db.select(db.transactionTags).get();
      expect(links.single.transactionID, refund.id);
      expect((await db.select(db.tags).get()).single.name, 'viaje');

      // The new ones have other ID, and they are still recognized
      final again = await import(
        csv,
        dateFormat: BackupDatabaseService.csvDateFormat,
      );
      expect(again.imported, 0);
      expect(await transactions(), hasLength(before.length));
    });
  });

  test('the transfers of the old files are not imported as incomes', () async {
    final headers = BackupDatabaseService.csvHeaders.take(8).join(';');
    final result = await import(
      '\uFEFF$headers\r\n'
      '16/03/2026 09:00;;;Transferencia;500.00;USD;Zelle;x\r\n'
      '16/03/2026 09:00;;;Gasto;-5.00;USD;Zelle;y',
      dateFormat: BackupDatabaseService.csvDateFormat,
    );

    expect(result.skippedTransferRows, 1);
    expect((await transactions()).single.value, -5);
  });

  test('only the repeated movements are skipped', () async {
    const headers = 'Fecha,Cuenta,Monto,Nota';
    const coffee = '2026-01-05,Banco,-2,Café';

    await import('$headers\n$coffee');
    final result = await import(
      '$headers\n$coffee\n$coffee\n2026-01-05,Banco,-2,Pan',
    );

    expect((result.imported, result.duplicates), (2, 1));
    expect(await transactions(), hasLength(3));
  });

  group('when nothing tells the movements apart', () {
    const headers = 'Fecha,Cuenta,Monto,Comercio';
    const file = '$headers\n2026-01-05,Banco,-2,Pan\n2026-01-06,Banco,-9,Gas';

    setUp(() => import('$headers\n2026-01-05,Banco,-2,Café'));

    test('nothing is saved until the user decides', () async {
      final result = await import(file);

      expect((result.imported, result.possibleDuplicates), (0, 1));
      expect(await transactions(), hasLength(1));
    });

    test('they can be imported', () async {
      final result = await import(file, skipPossibleDuplicates: false);

      expect((result.imported, result.duplicates), (2, 0));
      expect(await transactions(), hasLength(3));
    });

    test('they can be skipped', () async {
      final result = await import(file, skipPossibleDuplicates: true);

      expect((result.imported, result.duplicates), (1, 1));
      expect(await transactions(), hasLength(2));
    });
  });

  test('small amounts are not taken as repeated', () async {
    await import('Fecha,Cuenta,Monto\n2026-01-05,Banco,-0.00123');
    final result = await import(
      'Fecha,Cuenta,Monto\n2026-01-05,Banco,-0.00145',
    );
    expect(result.imported, 1);
  });

  test('the accounts are created in the currency of the rows', () async {
    await import(
      'Cuenta,Moneda,Monto\nBanesco,VES,-3650.00\nBanesco ,ves,-1\nZelle,,2\n'
      ',VES,3\n,USD,4\n',
    );

    expect(
      {for (final item in await accounts()) item.name: item.currencyId},
      {
        'Banesco': 'VES',
        'Zelle': 'USD',
        'Account imported VES': 'VES',
        'Account imported USD': 'USD',
      },
    );
  });

  test('amounts in other currency than the account are rejected', () async {
    await addAccount('Zelle');
    final account = (await accounts()).single;

    for (final name in ['Zelle', 'Banesco']) {
      await expectLater(
        import(
          'Cuenta,Moneda,Monto\n$name,VES,-3650.00',
          defaultAccount: account,
        ),
        throwsFormatException,
      );
    }
    expect(await transactions(), isEmpty);
  });

  test('the category can be a path or a name', () async {
    final child = await category('C10_1');
    final parent = await category('C10');

    await import(
      'Monto,Categoria\n-1,${parent.name} > ${child.name}\n'
      '-2,${parent.name.toUpperCase()}\n-3,unknown',
    );

    expect(
      {for (final item in await transactions()) item.value: item.categoryID},
      {-1: 'C10_1', -2: 'C10', -3: 'category'},
    );
  });

  group('nothing is saved', () {
    for (final (name, row) in [
      ('amount', '2026-01-01,Nueva,USD,no'),
      ('date', '2026-13-01,Nueva,USD,1'),
      ('currency', '2026-01-01,Nueva,XXQ,1'),
    ]) {
      test('with an invalid $name in the last row', () async {
        await expectLater(
          import('Fecha,Cuenta,Moneda,Monto\n2026-01-01,Nueva,USD,1\n$row'),
          throwsFormatException,
        );
        expect(await accounts(), isEmpty);
        expect(await transactions(), isEmpty);
      });
    }

    test('when the database fails half way', () async {
      await db.customStatement(
        'CREATE TRIGGER fail BEFORE INSERT ON transactions '
        "WHEN NEW.value = 25 BEGIN SELECT RAISE(ABORT, 'disk full'); END",
      );
      addTearDown(() => db.customStatement('DROP TRIGGER fail'));

      await expectLater(
        import(
          'Cuenta,Monto\n${[for (var i = 1; i <= 40; i++) 'Nueva,$i'].join('\n')}',
        ),
        throwsA(anything),
      );
      expect(await accounts(), isEmpty);
      expect(await transactions(), isEmpty);
    });
  });
}
