import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/account/balance_evolution.dart';
import 'package:nitido/core/database/services/transaction/balance_changes.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/budget/budget.dart';
import 'package:nitido/core/models/date-utils/periodicity.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';

import '../../../support/app_database.dart';

void main() {
  useAppDatabase();

  final dates = [
    for (var month = 1; month <= 13; month++) DateTime(2025, month),
  ];

  setUp(() async {
    await addRate(50, date: DateTime(2025));
    await addRate(100, date: DateTime(2025, 6));
    await addAccount('usd', iniValue: 1000);
    await addAccount(
      'ves',
      iniValue: 5000,
      currency: 'VES',
      date: DateTime(2025, 3, 10),
      trackedSince: DateTime(2025, 5),
    );
    await addAccount('savings', type: AccountType.saving);

    await addTransaction('i', 200, account: 'usd', date: DateTime(2025, 2, 3));
    await addTransaction('e', -70, account: 'usd', date: DateTime(2025, 7));
    await addTransaction('b', 9000, account: 'ves', date: DateTime(2025, 4, 2));
    await addTransaction('c', -800, account: 'ves', date: DateTime(2025, 8, 2));
    await addTransaction(
      'saved',
      300,
      account: 'usd',
      to: 'savings',
      date: DateTime(2025, 9, 5),
    );
    await addTransaction(
      'exchange',
      10,
      account: 'usd',
      to: 'ves',
      valueInDestiny: 1000,
      date: DateTime(2025, 10, 5),
    );
    await addTransaction(
      // Only the side of the dollars is tracked
      'untracked',
      10,
      account: 'usd',
      to: 'ves',
      rateApplied: 50,
      date: DateTime(2025, 4, 5),
    );
    for (final status in [
      TransactionStatus.pending,
      TransactionStatus.voided,
    ]) {
      await addTransaction(
        status.name,
        5000,
        account: 'usd',
        date: DateTime(2025, 2, 4),
        status: status,
      );
    }
    await addTransaction(
      'rule',
      4000,
      account: 'usd',
      date: DateTime(2025, 2, 4),
      repeatEach: Periodicity.month,
    );
  });

  for (final ids in [
    ['usd'],
    ['ves'],
    ['savings', 'ves'],
    ['usd', 'ves', 'savings'],
  ]) {
    test('the evolution has the balance of each date: $ids', () async {
      final accounts = (await AccountService.instance.getAccounts().first)
          .where((account) => ids.contains(account.id))
          .toList();

      final expected = [
        for (final date in <DateTime?>[...dates, null])
          await AccountService.instance
              .getAccountsMoney(accountIds: ids, date: date)
              .first,
      ];

      final evolution = await watchBalanceEvolution(
        accounts: accounts,
        dates: [...dates, null],
      ).first;

      expect(evolution, hasLength(14));
      for (final (index, value) in evolution.indexed) {
        expect(value, closeTo(expected[index], 1e-6), reason: '$index');
      }
      expect(evolution.toSet().length, greaterThan(1));
    });
  }

  test('a closed account counts only until it is closed', () async {
    // With money, like after changing an old transaction of it
    await addAccount('closed', iniValue: 400);
    await (db.update(db.accounts)..where((a) => a.id.equals('closed'))).write(
      AccountsCompanion(closingDate: Value(DateTime(2025, 6, 15))),
    );
    final accounts = (await AccountService.instance.getAccounts().first)
        .where((account) => account.id == 'closed')
        .toList();

    final evolution = await watchNativeBalanceEvolution(
      accounts: accounts,
      dates: [DateTime(2025, 6), DateTime(2025, 7), null],
    ).first;

    expect(evolution, [
      {'USD': 400.0},
      <String, double>{},
      <String, double>{},
    ]);
  });

  test('converted, a closed account counts as in getAccountsMoney', () async {
    // The header of the statistics is that, and their chart has to end at it
    await addAccount('closed', iniValue: 400);
    await (db.update(db.accounts)..where((a) => a.id.equals('closed'))).write(
      AccountsCompanion(closingDate: Value(DateTime(2025, 6, 15))),
    );
    final accounts = (await AccountService.instance.getAccounts().first)
        .where((account) => account.id == 'closed')
        .toList();

    final evolution = await watchBalanceEvolution(
      accounts: accounts,
      dates: [DateTime(2025, 7), null],
    ).first;

    final money = await AccountService.instance
        .getAccountsMoney(accountIds: ['closed'])
        .first;
    expect(money, 400);
    expect(evolution, [money, money]);
  });

  test('now only counts the open accounts', () async {
    await addAccount('closed', iniValue: 400);
    // Its time is chosen by hand, and can be later today
    await (db.update(db.accounts)..where((a) => a.id.equals('closed'))).write(
      AccountsCompanion(
        closingDate: Value(DateTime.now().add(const Duration(hours: 1))),
      ),
    );
    final accounts = (await AccountService.instance.getAccounts().first)
        .where((account) => account.id == 'closed')
        .toList();

    final evolution = await watchNativeBalanceEvolution(
      accounts: accounts,
      dates: [DateTime.now(), null],
    ).first;

    expect(evolution, [
      {'USD': 400.0},
      <String, double>{},
    ]);
  });

  test(
    'the changes are sorted by moment, not by the text of the date',
    () async {
      await db.delete(db.transactions).go();
      await addTransaction('later', 10, account: 'usd');
      await addTransaction('earlier', 100, account: 'usd');
      for (final (id, date) in [
        ('later', '2025-05-11T00:30:00.000 -04:00'),
        ('earlier', '2025-05-11T02:00:00.000Z'),
      ]) {
        await db.customStatement(
          'UPDATE transactions SET date = ? WHERE id = ?',
          [date, id],
        );
      }

      final evolution = await watchBalanceEvolution(
        accounts: (await AccountService.instance.getAccounts().first)
            .where((account) => account.id == 'usd')
            .toList(),
        dates: [DateTime.utc(2025, 5, 11, 3), DateTime.utc(2025, 5, 12)],
      ).first;

      expect(evolution, [1100, 1110]);
    },
  );

  test('the changes add up to the balance of the transactions', () async {
    for (final filters in [
      const TransactionFilterSet(),
      const TransactionFilterSet(accountsIDs: ['ves']),
      const TransactionFilterSet(excludeAccountsIDs: ['savings']),
      TransactionFilterSet(
        searchValue: 'category',
        minDate: DateTime(2025, 3),
        maxDate: DateTime(2025, 8),
      ),
    ]) {
      final total = <String, double>{};
      for (final change in await watchBalanceChanges(filters).first) {
        total.addAmount(change.currency, change.amount);
      }

      final expected = await TransactionService.instance
          .getTransactionsNativeBalance(filters: filters)
          .first;

      for (final currency in {...total.keys, ...expected.keys}) {
        expect(
          total[currency] ?? 0,
          closeTo(expected[currency] ?? 0, 1e-6),
          reason: '$filters $currency',
        );
      }
    }
  });

  test('a budget has the same value in its chart and in its card', () async {
    final budget = Budget(
      id: 'budget',
      name: 'budget',
      limitAmount: 100,
      startDate: DateTime(2025),
      endDate: DateTime(2025, 12, 31),
      trFilters: const TransactionFilterSetInDB(id: 'filter'),
    );

    final values = await budget.getValuesOnDates(dates).first;

    expect(values, [
      for (final date in dates) await budget.getValueOnDate(date).first,
    ]);
    expect(values.last, 78);
  });
}
