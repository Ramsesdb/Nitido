import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/account/balance_correction_service.dart';
import 'package:nitido/core/database/services/account/balance_evolution.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';

import '../../../support/app_database.dart';

void main() {
  useAppDatabase();

  final accounts = AccountService.instance;
  final corrections = BalanceCorrectionService.instance;

  // Without microseconds: the database compares the dates with milliseconds
  final now = DateTime.now().copyWith(microsecond: 0);
  DateTime daysAgo(int days) => now.subtract(Duration(days: days));

  Future<double> balance(String id, {DateTime? date}) => accounts
      .getAccountsMoney(
        accountIds: [id],
        date: date,
        convertToPreferredCurrency: false,
      )
      .first;

  Future<BalanceCorrectionInDB> correct(
    String account,
    double value, {
    DateTime? date,
  }) => corrections.add(account, value, date: date ?? daysAgo(1));

  setUp(() async {
    await addAccount('account', iniValue: 100);
    await addTransaction('old', -10, account: 'account', date: daysAgo(5));
  });

  test('fixes the balance from then on, not the one of the past', () async {
    final before = await balance('account', date: daysAgo(3));
    await correct('account', 500);

    expect(await balance('account'), 500);
    expect(await balance('account', date: daysAgo(3)), before);
    expect(before, 90);
  });

  test('only what is dated after it changes the balance', () async {
    await correct('account', 500);
    final correction =
        (await db.select(db.balanceCorrections).getSingle()).date;

    await addTransaction('before', -30, account: 'account', date: daysAgo(3));
    await addTransaction('at', -40, account: 'account', date: correction);
    expect(await balance('account'), 500);

    await addTransaction(
      'after',
      -20,
      account: 'account',
      date: correction.add(const Duration(seconds: 1)),
    );
    expect(await balance('account'), 480);

    // Moving one across it takes it out, or puts it in
    Future<void> move(String id, DateTime date) =>
        (db.update(db.transactions)..where((t) => t.id.equals(id))).write(
          TransactionsCompanion(date: Value(date)),
        );
    await move('before', now.subtract(const Duration(minutes: 1)));
    expect(await balance('account'), 450);
    await move('after', daysAgo(2));
    expect(await balance('account'), 470);

    await TransactionService.instance.deleteTransaction('old');
    expect(await balance('account'), 470);
  });

  test(
    'pending ones count only once they are accepted and dated after',
    () async {
      await correct('account', 500);
      await addTransaction(
        'pending',
        -50,
        account: 'account',
        date: daysAgo(4),
        status: TransactionStatus.pending,
      );
      final pending = (await TransactionService.instance
          .getTransactionById('pending')
          .first)!;

      await TransactionService.instance.acceptPendingTransaction(
        pending,
        date: pending.date,
      );
      expect(await balance('account'), 500);

      await TransactionService.instance.acceptPendingTransaction(
        pending,
        date: DateTime.now(),
      );
      expect(await balance('account'), 450);
    },
  );

  test('a second correction wins, and removing it goes back', () async {
    final first = await correct('account', 500, date: daysAgo(3));
    await addTransaction('between', -30, account: 'account', date: daysAgo(2));
    expect(await balance('account'), 470);

    final second = await correct('account', 90);
    expect(await balance('account'), 90);
    expect(await balance('account', date: daysAgo(2)), 500);

    await corrections.delete(second.id);
    expect(await balance('account'), 470);

    await corrections.delete(first.id);
    expect(await balance('account'), 60);
  });

  test('saved without any difference, it keeps older ones out', () async {
    await correct('account', 90);
    await addTransaction('older', -30, account: 'account', date: daysAgo(3));
    expect(await balance('account'), 90);
  });

  test('can be a debt', () async {
    await correct('account', -250.5);
    await addTransaction('after', 100, account: 'account', date: now);
    expect(await balance('account'), -150.5);
  });

  test('each side of a transfer takes its own one', () async {
    await addAccount('other', iniValue: 1000);
    await correct('account', 500, date: daysAgo(10));
    await correct('other', 800, date: daysAgo(2));

    await addTransaction(
      'transfer',
      50,
      account: 'account',
      to: 'other',
      date: daysAgo(5),
    );

    // Only the side that was not corrected after it. The 90 is the one of
    // before, corrected 10 days ago
    expect(await balance('account'), 440);
    expect(await balance('other'), 800);
  });

  test('converts each currency and adds them', () async {
    await addRate(50, date: daysAgo(30));
    await addAccount('ves', currency: 'VES', iniValue: 100);
    await correct('ves', 5000);
    await correct('account', 500);

    expect(await accounts.getAccountsMoney().first, closeTo(600, 1e-6));
  });

  test('counts the tracked movements after it', () async {
    await addAccount('tracked', iniValue: 100, trackedSince: daysAgo(4));
    await addTransaction('untracked', -1, account: 'tracked', date: daysAgo(6));
    await correct('tracked', 300, date: daysAgo(3));
    await addTransaction(
      'tracked after',
      -7,
      account: 'tracked',
      date: daysAgo(2),
    );
    expect(await balance('tracked'), 293);

    Future<double> preview(DateTime? trackedSince) => accounts
        .getAccountsMoneyPreview(
          accountId: 'tracked',
          simulatedTrackedSince: trackedSince,
          convertToPreferredCurrency: false,
        )
        .first;

    // Moving the tracking before it changes nothing, and after it does
    expect(await preview(null), 293);
    expect(await preview(daysAgo(1)), 300);
  });

  test('is not an income or an expense', () async {
    Future<double> total(TransactionFilterSet filters) => TransactionService
        .instance
        .getTransactionsValueBalance(filters: filters)
        .first;
    const filters = TransactionFilterSet(accountsIDs: ['account']);
    final before = await total(filters);

    await correct('account', 500);
    await addTransaction('older', -30, account: 'account', date: daysAgo(3));

    expect(await total(filters), before - 30);
  });

  test('hides the variation of a period that has it', () async {
    final account = (await accounts.getAccountById('account').first)!;
    Future<double> variation(DateTime start, DateTime? end) => accounts
        .getAccountsMoneyVariation(
          accounts: [account],
          startDate: start,
          endDate: end,
          convertToPreferredCurrency: false,
        )
        .first;
    expect(await variation(daysAgo(30), null), isNot(isNaN));

    await correct('account', 500, date: daysAgo(3));
    expect(await variation(daysAgo(30), null), isNaN);
    expect(await variation(daysAgo(30), daysAgo(2)), isNaN);
    // Not the ones of before or after it
    expect(await variation(daysAgo(10), daysAgo(4)), isNot(isNaN));
    expect(await variation(daysAgo(2), null), 0);
  });

  test('the balances change as they are added and removed', () async {
    final values = <double>[];
    final subscription = accounts
        .getAccountsMoney(
          accountIds: ['account'],
          convertToPreferredCurrency: false,
        )
        .listen(values.add);
    addTearDown(subscription.cancel);

    Future<void> expectLatest(double value) async {
      for (var i = 0; i < 200 && values.lastOrNull != value; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect(values.lastOrNull, value);
    }

    await expectLatest(90);
    final correction = await correct('account', 500);
    await expectLatest(500);
    await corrections.delete(correction.id);
    await expectLatest(90);
  });

  test('one of a phone whose clock is ahead counts now', () async {
    await correct('account', 500, date: now.add(const Duration(minutes: 5)));

    expect(await balance('account'), 500);
    expect(await balance('account', date: DateTime.now()), 500);
    final evolution = await watchNativeBalanceEvolution(
      accounts: await accounts.getAccounts().first,
      dates: [daysAgo(1), null],
    ).first;
    expect(evolution, [
      {'USD': 90.0},
      {'USD': 500.0},
    ]);
  });

  test('the evolution has the balance of each date', () async {
    await addRate(50, date: daysAgo(400));
    await addAccount(
      'ves',
      currency: 'VES',
      iniValue: 1000,
      date: daysAgo(60),
      trackedSince: daysAgo(45),
    );
    await addAccount('savings', type: AccountType.saving);

    for (final (id, value, days, to) in [
      ('a', 200.0, 50, null),
      ('b', -70.0, 40, null),
      ('c', 300.0, 35, 'savings'),
      ('d', 10.0, 30, 'ves'),
      ('e', -25.0, 12, null),
      ('f', 40.0, 3, 'savings'),
    ]) {
      await addTransaction(
        id,
        value,
        account: 'account',
        to: to,
        valueInDestiny: to == 'ves' ? 500 : null,
        date: daysAgo(days),
      );
    }
    await addTransaction('v', -100, account: 'ves', date: daysAgo(55));
    await addTransaction('w', -5, account: 'ves', date: daysAgo(10));

    // Two in an account, one in other with a transfer across them, and one of
    // another time zone
    await correct('account', 700, date: daysAgo(36));
    await correct('account', 60, date: daysAgo(8));
    await correct('ves', 3000, date: daysAgo(30));
    await correct('savings', 100, date: daysAgo(33));
    await db.customStatement(
      'INSERT INTO balanceCorrections VALUES (?, ?, ?, ?)',
      ['elsewhere', 'savings', daysAgo(5).toUtc().toIso8601String(), 250.0],
    );

    final dates = <DateTime?>[
      for (var days = 70; days > 0; days -= 2) daysAgo(days),
      daysAgo(36),
      daysAgo(36).add(const Duration(milliseconds: 1)),
      daysAgo(8),
    ]..sort((a, b) => a!.compareTo(b!));

    for (final ids in [
      ['account'],
      ['ves'],
      ['savings', 'ves'],
      ['account', 'ves', 'savings'],
    ]) {
      final selected = (await accounts.getAccounts().first)
          .where((account) => ids.contains(account.id))
          .toList();
      final evolution = await watchBalanceEvolution(
        accounts: selected,
        dates: [...dates, null],
      ).first;

      for (final (index, date) in [...dates, null].indexed) {
        expect(
          evolution[index],
          closeTo(
            await accounts.getAccountsMoney(accountIds: ids, date: date).first,
            1e-6,
          ),
          reason: '$ids on $date',
        );
      }
    }
  });
}
