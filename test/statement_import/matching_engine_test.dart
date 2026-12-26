import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/services/statement_import/matching_engine.dart';
import 'package:nitido/core/services/statement_import/models/extracted_row.dart';

import '../support/app_database.dart';
import '../support/app_widgets.dart';

ExtractedRow _row(String id, String kind, double amount, DateTime date) =>
    ExtractedRow(
      id: id,
      amount: amount,
      kind: kind,
      date: date,
      description: id,
    );

Future<void> _transfer(
  String id, {
  required String from,
  required String to,
  required double value,
  double? valueInDestiny,
  required DateTime date,
}) => AppDB.instance
    .into(AppDB.instance.transactions)
    .insert(
      TransactionInDB(
        id: id,
        date: date,
        accountID: from,
        receivingAccountID: to,
        value: value,
        valueInDestiny: valueInDestiny,
        type: TransactionType.transfer,
        isHidden: false,
        createdAt: DateTime.now(),
      ),
    );

void main() {
  useAppDatabase();
  setUp(setUpAppWidgets);

  Future<Map<String, bool>> match(List<ExtractedRow> rows) async => {
    for (final r in await MatchingEngine().matchRows(
      accountId: 'BDV',
      rows: rows,
      trackedSince: null,
    ))
      r.row.id: r.existsInApp,
  };

  test('a transfer received in the account is recognised', () async {
    await addAccount('BDV');
    await addAccount('Efectivo');
    await _transfer(
      't',
      from: 'Efectivo',
      to: 'BDV',
      value: 200,
      date: DateTime(2026, 4, 10, 9),
    );
    expect(await match([_row('in', 'income', 200, DateTime(2026, 4, 10))]), {
      'in': true,
    });
  });

  test('a received transfer is compared by the amount that arrived', () async {
    await addAccount('BDV', currency: 'VES');
    await addAccount('Binance');
    await _transfer(
      't',
      from: 'Binance',
      to: 'BDV',
      value: 10,
      valueInDestiny: 5000,
      date: DateTime(2026, 4, 10, 9),
    );
    expect(await match([_row('in', 'income', 5000, DateTime(2026, 4, 10))]), {
      'in': true,
    });
  });

  test('a transfer sent from the account is still recognised', () async {
    await addAccount('BDV');
    await addAccount('Efectivo');
    await _transfer(
      't',
      from: 'BDV',
      to: 'Efectivo',
      value: 70,
      date: DateTime(2026, 4, 10, 9),
    );
    expect(await match([_row('out', 'expense', 70, DateTime(2026, 4, 10))]), {
      'out': true,
    });
  });

  test('an income row never takes the place of an expense', () async {
    await addAccount('BDV');
    await addTransaction(
      'e',
      -50,
      account: 'BDV',
      date: DateTime(2026, 4, 10, 9),
    );
    expect(
      await match([
        _row('income', 'income', 50, DateTime(2026, 4, 10)),
        _row('expense', 'expense', 50, DateTime(2026, 4, 10)),
      ]),
      {'income': false, 'expense': true},
    );
  });

  // Banks can register a purchase the next day
  test('a late-night purchase posted the next day is recognised', () async {
    await addAccount('BDV');
    await addTransaction(
      'e',
      -80,
      account: 'BDV',
      date: DateTime(2026, 4, 10, 23, 30),
    );
    expect(await match([_row('out', 'expense', 80, DateTime(2026, 4, 11))]), {
      'out': true,
    });
  });

  test('a same-day match wins over a neighbouring day', () async {
    await addAccount('BDV');
    await addTransaction(
      'e',
      -80,
      account: 'BDV',
      date: DateTime(2026, 4, 10, 9),
    );
    expect(
      await match([
        _row('next', 'expense', 80, DateTime(2026, 4, 11)),
        _row('same', 'expense', 80, DateTime(2026, 4, 10)),
      ]),
      {'next': false, 'same': true},
    );
  });
}
