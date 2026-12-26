import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';

/// Money that a transaction gives to an account, or takes from it when it is
/// negative. A transfer has two: one for each account.
typedef BalanceChange = ({
  DateTime date,
  TransactionType type,
  String accountId,
  String currency,
  double amount,
});

extension CountedTransactions on TransactionFilterSet {
  /// This filter without the transactions that do not change any balance: the
  /// pending and voided ones, and the recurrent rules.
  TransactionFilterSet get onlyCounted => copyWith(
    status: TransactionStatus.getStatusThatCountsForStats(status),
    isRecurrent: isRecurrent ?? false,
  );
}

/// What the transactions change in the balance of the accounts, the oldest
/// first. The total is the one of
/// `TransactionService.getTransactionsNativeBalance`, but this one allows to
/// split it by date with a single query.
Stream<List<BalanceChange>> watchBalanceChanges(TransactionFilterSet filters) {
  final db = AppDB.instance;

  // The filters use these names
  final t = db.alias(db.transactions, 't');
  final a = db.alias(db.accounts, 'a');
  final ra = db.alias(db.accounts, 'ra');
  final c = db.alias(db.categories, 'c');
  final pc = db.alias(db.categories, 'pc');
  final currency = db.alias(db.currencies, 'accountCurrency');
  final receivingCurrency = db.alias(db.currencies, 'receivingAccountCurrency');

  final query =
      db.selectOnly(t).join([
          innerJoin(a, a.id.equalsExp(t.accountID)),
          leftOuterJoin(ra, ra.id.equalsExp(t.receivingAccountID)),
          leftOuterJoin(c, c.id.equalsExp(t.categoryID)),
        ])
        ..addColumns([
          t.date,
          t.type,
          t.value,
          t.valueInDestiny,
          t.exchangeRateApplied,
          a.id,
          a.currencyId,
          a.trackedSince,
          ra.id,
          ra.currencyId,
          ra.trackedSince,
        ])
        ..where(
          filters.onlyCounted.toTransactionExpression()!(
            t,
            a,
            currency,
            ra,
            receivingCurrency,
            c,
            pc,
          ),
        );

  /// Whether the side of a transfer that belongs to the account counts
  bool accountCounts(TypedResult row, Accounts account) {
    final trackedSince = row.read(account.trackedSince);

    return (filters.accountsIDs?.contains(row.read(account.id)) ?? true) &&
        (!filters.respectTrackedSince ||
            trackedSince == null ||
            !row.read(t.date)!.isBefore(trackedSince));
  }

  return query.watch().map((rows) {
    final changes = <BalanceChange>[];

    for (final row in rows) {
      final date = row.read(t.date)!;
      final type = row.readWithConverter(t.type)!;
      final value = row.read(t.value)!;
      final origin = row.read(a.currencyId)!;
      final accountId = row.read(a.id)!;

      if (!type.isTransfer) {
        changes.add((
          date: date,
          type: type,
          accountId: accountId,
          currency: origin,
          amount: value,
        ));
        continue;
      }

      if (accountCounts(row, a)) {
        changes.add((
          date: date,
          type: type,
          accountId: accountId,
          currency: origin,
          amount: -value,
        ));
      }

      final destiny = row.read(ra.currencyId);
      if (destiny == null || !accountCounts(row, ra)) continue;

      final rate = row.read(t.exchangeRateApplied);
      final received =
          row.read(t.valueInDestiny) ??
          (destiny == origin
              ? value
              : rate == null
              ? null
              : value * rate);

      if (received != null) {
        changes.add((
          date: date,
          type: type,
          accountId: row.read(ra.id)!,
          currency: destiny,
          amount: received,
        ));
      }
    }

    // Not in SQL: the dates are texts there, and can have different time zones
    return changes..sortBy((change) => change.date);
  });
}

extension AddToCurrency on Map<String, double> {
  void addAmount(String currency, double amount) =>
      update(currency, (sum) => sum + amount, ifAbsent: () => amount);
}
