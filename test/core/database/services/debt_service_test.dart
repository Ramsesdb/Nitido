import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/debts/debt_service.dart';
import 'package:nitido/core/models/debt/debt_direction.enum.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';

import '../../../support/app_database.dart';

void main() {
  useAppDatabase();

  final service = DebtService.instance;

  Future<void> addDebt({
    String currency = 'USD',
    double initialAmount = 0,
    DebtDirection type = DebtDirection.borrowed,
  }) => db
      .into(db.debts)
      .insert(
        DebtInDB(
          id: 'debt',
          name: 'debt',
          type: type,
          iconId: 'wallet',
          currencyId: currency,
          initialAmount: initialAmount,
          startDate: DateTime(2026),
        ),
      );

  Future<void> addMovement(
    String id,
    double value, {
    String account = 'ves',
    DateTime? date,
    double? rateApplied,
    TransactionStatus? status = TransactionStatus.reconciled,
  }) => addTransaction(
    id,
    value,
    account: account,
    date: date,
    rateApplied: rateApplied,
    // As the app saves it, with the dollar preferred
    rateCurrency: rateApplied == null ? null : 'USD',
    status: status,
    debtId: 'debt',
  );

  Future<({double total, double remaining})> amounts() async {
    final debt = (await service.getDebtById('debt').first)!;

    return (
      total: await service.getDebtTotalAmount(debt).first,
      remaining: await service.getDebtRemainingAmount(debt).first,
    );
  }

  setUp(() async {
    await addAccount('usd', iniValue: 1000);
    await addAccount('ves', currency: 'VES', iniValue: 1000000);
  });

  test('what was paid stays paid after a devaluation', () async {
    await addRate(50, date: DateTime(2026, 2, 1));
    await addDebt(initialAmount: 100);
    await addMovement('paid', -5000, date: DateTime(2026, 2, 2));

    expect((await amounts()).remaining, 0);

    await addRate(200, date: DateTime(2026, 7, 1));
    expect(await amounts(), (total: 100, remaining: 0));
  });

  test('uses the rate that the user applied to the payment', () async {
    await addRate(50, date: DateTime(2026, 2, 1));
    await addDebt(initialAmount: 100);
    await addMovement(
      'paid',
      -6000,
      date: DateTime(2026, 2, 2),
      rateApplied: 1 / 60,
    );

    expect((await amounts()).remaining, 0);
  });

  test(
    'changing the preferred currency does not change what was paid',
    () async {
      await addRate(500);
      await addRate(1 / 1.12, currency: 'EUR');
      await addAccount('eur', currency: 'EUR', iniValue: 1000);
      await addDebt(currency: 'VES', initialAmount: 100000);
      await addTransaction(
        'paid',
        -100,
        account: 'eur',
        rateApplied: 1.12,
        rateSource: 'bcv',
        rateCurrency: 'USD',
        debtId: 'debt',
      );

      expect((await amounts()).remaining, closeTo(44000, 1e-6));

      await setPreferences(currency: 'VES');
      expect((await amounts()).remaining, closeTo(44000, 1e-6));
    },
  );

  test('a debt in bolivars does not depend on any rate', () async {
    await addRate(100);
    await addRate(200, source: 'paralelo');
    await addDebt(currency: 'VES', type: DebtDirection.lent);
    await addMovement('lent', -10000, rateApplied: 1 / 200);

    expect(await amounts(), (total: 10000, remaining: 10000));

    await setPreferences(source: 'paralelo');
    expect(await amounts(), (total: 10000, remaining: 10000));

    await setPreferences(currency: 'VES');
    expect(await amounts(), (total: 10000, remaining: 10000));

    await addMovement('returned', 4000);
    expect(await amounts(), (total: 10000, remaining: 6000));
  });

  test('mixes payments in several currencies', () async {
    await addRate(50, date: DateTime(2026, 2, 1));
    await addDebt(initialAmount: 100);
    await addMovement('usd', -30, account: 'usd');
    await addMovement('ves', -1000, date: DateTime(2026, 2, 2));
    await addMovement('more', 10, account: 'usd');

    expect(await amounts(), (total: 110, remaining: 60));
  });

  test('the pending and the voided movements do not count', () async {
    await addDebt(initialAmount: 100);
    await addMovement(
      'pending',
      -30,
      account: 'usd',
      status: TransactionStatus.pending,
    );
    await addMovement(
      'voided',
      -30,
      account: 'usd',
      status: TransactionStatus.voided,
    );
    await addMovement('old', -5, account: 'usd', status: null);

    expect(await amounts(), (total: 100, remaining: 95));
  });
}
