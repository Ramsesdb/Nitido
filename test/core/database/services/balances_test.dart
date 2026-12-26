import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/models/date-utils/periodicity.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';

import '../../../support/app_database.dart';

void main() {
  useAppDatabase();

  final accounts = AccountService.instance;
  final transactions = TransactionService.instance;

  final now = DateTime.now();
  DateTime daysAgo(int days) => DateTime(now.year, now.month, now.day - days);

  Matcher money(num value) => closeTo(value, 1e-6);

  Future<double> total({List<String>? of, DateTime? date}) =>
      accounts.getAccountsMoney(accountIds: of, date: date).first;

  /// Balance of an account in its own currency
  Future<double> balance(String id) async => accounts
      .getAccountMoney(account: (await accounts.getAccountById(id).first)!)
      .first;

  test('a huge balance, as of bolivars, is not cut', () async {
    // More than 92.233.720.368,55: eight decimals of it do not fit in an int
    await addAccount('ves', currency: 'VES', iniValue: 98765432109.55);

    expect(await balance('ves'), money(98765432109.55));
    expect(
      await accounts.getAccountsMoney(convertToPreferredCurrency: false).first,
      money(98765432109.55),
    );
  });

  test('every screen gives the same amount of money', () async {
    await addRate(40, date: daysAgo(30));
    await addRate(50);
    await addAccount('usd', iniValue: 100);
    await addAccount('ves', currency: 'VES', iniValue: 1000);
    await addTransaction('i', 500, account: 'ves', date: daysAgo(10));
    await addTransaction('e', -20, account: 'usd', date: daysAgo(10));
    await addTransaction(
      't',
      10,
      account: 'usd',
      to: 'ves',
      valueInDestiny: 450,
      date: daysAgo(5),
    );

    expect(await balance('usd'), 70);
    expect(await balance('ves'), 1950);
    expect(await total(of: ['ves']), money(39));
    expect(await total(), money(70 + 39));

    // The initial balances and the movements, each one with its own query
    final movements = await transactions.getTransactionsValueBalance().first;
    expect(100 + 1000 / 50 + movements, money(109));

    final result = await transactions
        .getTransactionsCountAndBalanceWithMissing()
        .first;
    expect(result.numberOfRes, 3);
    expect(result.valueSum, money(movements));
    expect(result.missingRateCurrencies, isEmpty);

    expect(
      await transactions.getValueBalanceForTarget(targetCurrency: 'VES').first,
      money(movements * 50),
    );

    final list = await transactions.getTransactions().first;
    expect(
      list
          .where((transaction) => !transaction.isTransfer)
          .map((transaction) => transaction.currentValueInPreferredCurrency),
      unorderedEquals([money(10), money(-20)]),
    );
  });

  test('the market only changes the money in bolivars', () async {
    await addRate(40);
    await addRate(50, source: 'paralelo');
    await addAccount('usd', iniValue: 100);
    await addAccount('ves', currency: 'VES', iniValue: 1000);

    expect(await total(), money(125));
    await setPreferences(source: 'paralelo');
    expect(await total(), money(120));

    await setPreferences(currency: 'VES');
    expect(await total(), money(6000));
    await setPreferences(source: 'bcv');
    expect(await total(), money(5000));
  });

  test(
    'without a rate, the money is left out instead of taken as 1 to 1',
    () async {
      await addAccount('usd', iniValue: 100);
      await addAccount('ves', currency: 'VES', iniValue: 1000);
      await addTransaction('i', 500, account: 'ves');

      expect(await total(), 100);
      expect(await balance('ves'), 1500);

      final result = await transactions
          .getTransactionsCountAndBalanceWithMissing()
          .first;
      expect(result.valueSum, 0);
      expect(result.missingRateCurrencies, {'VES'});
    },
  );

  group('a past balance', () {
    test('uses the rate of that day for everything', () async {
      await addRate(50, date: daysAgo(60));
      await addRate(200, date: daysAgo(10));
      await addAccount('ves', currency: 'VES', iniValue: 10000);
      await addTransaction('e', -5000, account: 'ves', date: daysAgo(40));

      expect(await total(date: daysAgo(50)), money(200));
      expect(await total(date: daysAgo(30)), money(100));
      expect(await total(), money(25));
    });

    test('uses the oldest rate for the days before it', () async {
      await addRate(50, date: daysAgo(10));
      await addAccount('ves', currency: 'VES', iniValue: 1000);

      expect(await total(date: daysAgo(30)), money(20));
    });

    test('does not count the accounts that were not open yet', () async {
      await addAccount('old', iniValue: 100);
      await addAccount('new', iniValue: 30, date: daysAgo(5));

      expect(await total(date: daysAgo(10)), 100);
      expect(await total(), 130);
    });

    test(
      'compares with the money of the beginning, not with its sign',
      () async {
        Future<double> variation({
          required double start,
          double change = 0,
        }) async {
          await db.delete(db.transactions).go();
          await db.delete(db.accounts).go();
          await addAccount('a', iniValue: start);
          if (change != 0) await addTransaction('t', change, account: 'a');

          return accounts
              .getAccountsMoneyVariation(
                accounts: await accounts.getAccounts().first,
                startDate: daysAgo(20),
                endDate: now.add(const Duration(days: 1)),
              )
              .first;
        }

        expect(await variation(start: 100, change: 50), money(0.5));
        expect(await variation(start: -100, change: -50), money(-0.5));
        expect(await variation(start: -100, change: 50), money(0.5));
        expect(await variation(start: 0), 0);
        // There is nothing to compare with
        expect(await variation(start: 0, change: 100), isNaN);
      },
    );
  });

  group('do not count', () {
    test('the pending, the voided and the future transactions', () async {
      await addAccount('a', iniValue: 100);
      await addTransaction('ok', -1, account: 'a');
      await addTransaction('old', -2, account: 'a', status: null);
      await addTransaction(
        'pending',
        -10,
        account: 'a',
        status: TransactionStatus.pending,
      );
      await addTransaction(
        'voided',
        -20,
        account: 'a',
        status: TransactionStatus.voided,
      );
      await addTransaction(
        'future',
        -40,
        account: 'a',
        date: now.add(const Duration(days: 2)),
      );

      expect(await total(), 97);
    });

    test('the recurrent payments that the user has not accepted', () async {
      await addAccount('a', iniValue: 100);
      await addAccount('b');
      await addTransaction('e', -1, account: 'a');
      await addTransaction(
        'rent',
        -50,
        account: 'a',
        repeatEach: Periodicity.month,
      );
      await addTransaction(
        'savings',
        30,
        account: 'a',
        to: 'b',
        repeatEach: Periodicity.month,
      );

      expect(await balance('a'), 99);
      expect(await balance('b'), 0);

      const expenses = TransactionFilterSet(
        transactionTypes: [TransactionType.expense],
      );
      expect(
        await transactions.getTransactionsValueBalance(filters: expenses).first,
        -1,
      );
      expect(
        await transactions
            .getValueBalanceForTarget(filters: expenses, targetCurrency: 'USD')
            .first,
        -1,
      );
      expect(
        (await transactions
                .getTransactionsCountAndBalanceWithMissing(filters: expenses)
                .first)
            .numberOfRes,
        1,
      );
    });
  });

  group('what is previous to the start of the tracking', () {
    test('does not change the balance, but does count for the stats', () async {
      await addAccount('a', iniValue: 100, trackedSince: daysAgo(10));
      await addTransaction('before', -40, account: 'a', date: daysAgo(11));
      await addTransaction('same', -5, account: 'a', date: daysAgo(10));
      await addTransaction('after', -1, account: 'a', date: daysAgo(3));

      expect(await balance('a'), 94);
      expect(await transactions.getTransactionsValueBalance().first, -46);

      Future<double> preview(DateTime? trackedSince) => accounts
          .getAccountsMoneyPreview(
            accountId: 'a',
            simulatedTrackedSince: trackedSince,
          )
          .first;

      expect(await preview(daysAgo(10)), 94);
      expect(await preview(daysAgo(5)), 99);
      expect(await preview(null), 54);
    });

    test('only affects to its account in the transfers', () async {
      await addAccount('a', iniValue: 100, trackedSince: daysAgo(10));
      await addAccount('b', iniValue: 20);
      await addTransaction(
        'before',
        30,
        account: 'a',
        to: 'b',
        date: daysAgo(15),
      );

      // The 100 of `a` are what was left after sending the 30
      expect(await balance('a'), 100);
      expect(await balance('b'), 50);
      expect(await total(), 150);

      await addTransaction('after', 10, account: 'a', to: 'b');

      expect(await balance('a'), 90);
      expect(await balance('b'), 60);
      expect(await total(), 150);
    });
  });

  group('a transfer', () {
    setUp(() async {
      await addRate(50);
      await addAccount('usd', iniValue: 100);
      await addAccount('ves', currency: 'VES');
      await addAccount('usd2');
    });

    test(
      'between accounts with the same currency does not change the total',
      () async {
        await addTransaction('t', 30, account: 'usd', to: 'usd2');

        expect(await balance('usd'), 70);
        expect(await balance('usd2'), 30);
        expect(await total(), 100);
      },
    );

    test('without the amount received uses the rate that it has', () async {
      await addTransaction('t', 30, account: 'usd', to: 'ves', rateApplied: 45);

      expect(await balance('ves'), 1350);
    });

    test(
      'without any of them, does not give dollars as if they were bolivars',
      () async {
        await addTransaction('t', 30, account: 'usd', to: 'ves');

        expect(await balance('usd'), 70);
        expect(await balance('ves'), 0);
      },
    );
  });
}
