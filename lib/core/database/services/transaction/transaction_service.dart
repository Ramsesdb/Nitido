import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/exchange-rate/exchange_rate_service.dart';
import 'package:nitido/core/services/attachments/attachment_model.dart';
import 'package:nitido/core/services/attachments/attachments_service.dart';
import 'package:nitido/core/database/utils/drift_utils.dart';
import 'package:nitido/core/extensions/numbers.extensions.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate_table.dart';
import 'package:nitido/core/models/transaction/transaction.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/services/rate_providers/rate_source.dart';
import 'package:nitido/core/utils/uuid.dart';
import 'package:rxdart/rxdart.dart';

/// Count and converted balance of some transactions.
///
/// The transactions in any of the [missingRateCurrencies] are not part of
/// [valueSum], because the app does not know their exchange rate. Tell the user
/// when there are some, to make clear that the total is partial.
class TransactionQueryStatResultWithMissing {
  final int numberOfRes;
  final double valueSum;
  final Set<String> missingRateCurrencies;

  TransactionQueryStatResultWithMissing({
    required this.numberOfRes,
    required this.valueSum,
    required this.missingRateCurrencies,
  });

  bool get hasMissingRates => missingRateCurrencies.isNotEmpty;
}

typedef TransactionQueryOrderBy =
    OrderBy Function(
      Transactions transaction,
      Accounts account,
      Currencies accountCurrency,
      Accounts receivingAccount,
      Currencies receivingAccountCurrency,
      Categories c,
      Categories,
    );

class TransactionService {
  final AppDB db;
  final AttachmentsService attachmentsService;
  final ExchangeRateService exchangeRateService;

  TransactionService._(this.db)
    : attachmentsService = AttachmentsService.instance,
      exchangeRateService = ExchangeRateService.instance;

  @visibleForTesting
  TransactionService.forTesting(this.db, {required this.attachmentsService})
    : exchangeRateService = ExchangeRateService.forTesting(db);

  static final TransactionService instance = TransactionService._(
    AppDB.instance,
  );

  /// Create a transaction atomically with audit log
  Future<int> insertTransaction(TransactionInDB transaction) async {
    if (transaction.receivingAccountID == transaction.accountID) {
      throw ArgumentError('A transfer needs two different accounts');
    }

    return db.transaction(() async {
      final toReturn = await db.into(db.transactions).insert(transaction);

      // To update the getAccountsData() function results
      db.markTablesUpdated([db.accounts, db.transactions]);

      return toReturn;
    });
  }

  /// Update a transaction atomically with audit log
  Future<int> updateTransaction(TransactionInDB transaction) async {
    return db.transaction(() async {
      final toReturn = await db.update(db.transactions).replace(transaction);

      // To update the getAccountsData() function results
      db.markTablesUpdated([db.accounts, db.transactions]);

      return toReturn ? 1 : 0;
    });
  }

  /// Changes the same fields of several transactions: all of them or, if
  /// something fails, none.
  Future<void> updateTransactions(
    Iterable<String> ids,
    TransactionsCompanion changes,
  ) async {
    await (db.update(
      db.transactions,
    )..where((t) => t.id.isIn(ids))).write(changes);

    // To update the getAccountsData() function results
    db.markTablesUpdated([db.accounts, db.transactions]);
  }

  /// Updates a recurrent transaction to its next payment iteration.
  ///
  /// This function updates a given recurrent transaction by advancing its date
  /// to the next scheduled payment and decrementing the remaining iterations count,
  /// if applicable. The updated transaction is then saved to the database.
  Future<int> setTransactionNextPayment(MoneyTransaction transaction) {
    int? remainingIterations =
        transaction.recurrentInfo.ruleRecurrentLimit!.remainingIterations;

    return updateTransaction(
      transaction.copyWith(
        date: transaction.followingDateToNext,
        remainingTransactions: remainingIterations != null
            ? Value(remainingIterations - 1)
            : const Value(null),
      ),
    );
  }

  /// Creates the transaction of the next payment of a recurrent rule, and moves
  /// the rule to the following one. The rule is deleted if it was the last.
  ///
  /// The payment is of [value], if the user says that it was not the expected
  /// amount. The rule does not change.
  Future<void> acceptNextPayment(
    MoneyTransaction rule, {
    required DateTime date,
    double? value,
  }) => db.transaction(() async {
    final payment = (await _updateRate(rule, date, value: value)).copyWith(
      id: generateUUID(),
      fixedValue: const Value(null),
      fixedCurrency: const Value(null),
      fixedRateSource: const Value(null),
      createdAt: DateTime.now(),
      modifiedAt: const Value(null),

      // The new transaction will be no-recurrent always
      intervalEach: const Value(null),
      intervalPeriod: const Value(null),
      endDate: const Value(null),
      remainingTransactions: const Value(null),
    );

    await insertTransaction(payment);

    await db.batch(
      (batch) => batch.insertAll(db.transactionTags, [
        for (final tag in rule.tags)
          TransactionTag(transactionID: payment.id, tagID: tag.id),
      ]),
    );

    await (rule.isOnLastPayment
        ? deleteTransaction(rule.id)
        : setTransactionNextPayment(rule));
  });

  /// Accepts a transaction that is pending.
  Future<void> acceptPendingTransaction(
    MoneyTransaction transaction, {
    required DateTime date,
  }) async => updateTransaction(await _updateRate(transaction, date));

  /// The transaction as if it was made on [date], without any status.
  ///
  /// Until now it had the exchange rate of the day when it was written. It is
  /// only kept if the user typed it.
  Future<TransactionInDB> _updateRate(
    MoneyTransaction transaction,
    DateTime date, {
    double? value,
  }) async {
    final rates = await exchangeRateService.watchRates().first;
    final fixedValue = transaction.fixedValue;
    final expected =
        transaction.fixedValueAt(rates, date: date) ?? transaction.value;
    final amount = value ?? expected;

    final toReturn = transaction.copyWith(
      date: date,
      status: const Value(null),
      value: amount,
    );

    if (fixedValue != null &&
        transaction.fixedCurrency == _preferredCurrency &&
        amount != expected &&
        amount != 0) {
      // What was received says the rate that was really applied
      return toReturn.copyWith(
        exchangeRateApplied: Value(fixedValue / amount),
        exchangeRateSource: Value(RateSource.manual.dbValue),
        exchangeRateCurrency: Value(_preferredCurrency),
      );
    }

    final source = transaction.exchangeRateSource;

    if (fixedValue == null &&
        source != null &&
        RateSource.fromDb(source) == RateSource.manual) {
      return toReturn;
    }

    final receivingAccount = transaction.receivingAccount;

    final knownRates = rates.ratesBetween(
      transaction.account.currencyId,
      receivingAccount?.currencyId ?? _preferredCurrency,
      date: date,
      source: appStateSettings[SettingKey.preferredRateSource],
    );
    final fixedSource = transaction.fixedRateSource;
    final rate =
        knownRates.entries.firstWhereOrNull(
          (rate) => rate.key.dbValue == fixedSource,
        ) ??
        knownRates.entries.firstOrNull;

    if (rate == null) return toReturn;

    return toReturn.copyWith(
      exchangeRateApplied: Value(rate.value),
      exchangeRateSource: Value(rate.key.dbValue),
      exchangeRateCurrency: Value(
        receivingAccount == null ? _preferredCurrency : null,
      ),
      valueInDestiny: receivingAccount == null
          ? const Value.absent()
          : Value(
              (transaction.value * rate.value).roundWithDecimals(
                receivingAccount.currency.decimalPlaces,
              ),
            ),
    );
  }

  /// Delete a transaction atomically with audit log
  Future<int> deleteTransaction(String transactionId) async {
    return db.transaction(() async {
      // Keep attachments in sync with transaction lifecycle.
      await attachmentsService.deleteByOwner(
        ownerType: AttachmentOwnerType.transaction,
        ownerId: transactionId,
      );

      final result = await (db.delete(
        db.transactions,
      )..where((tbl) => tbl.id.equals(transactionId))).go();

      // Notify streams watching these tables to update balance displays
      db.markTablesUpdated([db.accounts, db.transactions]);

      return result;
    });
  }

  Stream<List<MoneyTransaction>> getTransactionsFromPredicate({
    Expression<bool> Function(
      Transactions,
      Accounts,
      Currencies,
      Accounts,
      Currencies,
      Categories,
      Categories,
    )?
    predicate,
    OrderBy Function(
      Transactions transaction,
      Accounts account,
      Currencies accountCurrency,
      Accounts receivingAccount,
      Currencies receivingAccountCurrency,
      Categories c,
      Categories,
    )?
    orderBy,
    int? limit,
    int? offset,
  }) {
    final transactions = db
        .getTransactionsWithFullData(
          predicate: predicate,
          orderBy: orderBy,
          limit: (t, a, accountCurrency, ra, receivingAccountCurrency, c, pc) =>
              Limit(limit ?? -1, offset),
        )
        .watch();

    return Rx.combineLatest2(transactions, exchangeRateService.watchRates(), (
      transactions,
      rates,
    ) {
      for (final transaction in transactions) {
        _setValuesInPreferredCurrency(transaction, rates);
      }

      return transactions;
    });
  }

  void _setValuesInPreferredCurrency(
    MoneyTransaction transaction,
    ExchangeRateTable rates,
  ) {
    double? convert(double value, Account account) => rates.convert(
      value,
      from: account.currencyId,
      to: _preferredCurrency,
      source: appStateSettings[SettingKey.preferredRateSource],
    );

    transaction.currentFixedValue = transaction.fixedValueAt(rates);

    final rateApplied = transaction.exchangeRateApplied;

    // The rate applied to a transfer is not to the preferred currency, and the
    // one of the rest may be to another one
    transaction.currentValueInPreferredCurrency =
        convert(transaction.value, transaction.account) ??
        (rateApplied == null ||
                transaction.exchangeRateCurrency != _preferredCurrency
            ? null
            : transaction.value * rateApplied);

    if ((transaction.valueInDestiny, transaction.receivingAccount) case (
      final value?,
      final account?,
    )) {
      transaction.currentValueInDestinyInPreferredCurrency = convert(
        value,
        account,
      );
    }
  }

  String get _preferredCurrency =>
      appStateSettings[SettingKey.preferredCurrency] ??
      ExchangeRateTable.baseCurrency;

  /// Get transactions from the DB based on some filters.
  ///
  /// By default, the transactions will be returned ordered by date
  Stream<List<MoneyTransaction>> getTransactions({
    TransactionFilterSet? filters,
    TransactionQueryOrderBy? orderBy,
    int? limit,
    int? offset,
  }) {
    return getTransactionsFromPredicate(
      predicate: filters?.toTransactionExpression(),
      orderBy:
          orderBy ??
          (p0, p1, p2, p3, p4, p5, p6) => OrderBy([
            OrderingTerm(expression: p0.date, mode: OrderingMode.desc),
          ]),
      limit: limit,
      offset: offset,
    );
  }

  Stream<int> countTransactions({
    TransactionFilterSet filters = const TransactionFilterSet(),
  }) => _countAndSum(filters).map((stats) => stats.count);

  /// Balance of the transactions in the preferred currency, with the rates of
  /// [exchDate] or the current ones.
  ///
  /// The transactions in currencies without a known rate are left out. Use
  /// [getTransactionsCountAndBalanceWithMissing] to know if there are some.
  Stream<double> getTransactionsValueBalance({
    TransactionFilterSet filters = const TransactionFilterSet(),
    bool convertToPreferredCurrency = true,
    DateTime? exchDate,
  }) => convertToPreferredCurrency
      ? getTransactionsCountAndBalanceWithMissing(
          filters: filters,
          exchDate: exchDate,
        ).map((result) => result.valueSum)
      : getTransactionsNativeBalance(
          filters: filters,
        ).map((balance) => balance.values.sum);

  /// Same as [getTransactionsValueBalance], with the number of transactions and
  /// the currencies that could not be converted.
  Stream<TransactionQueryStatResultWithMissing>
  getTransactionsCountAndBalanceWithMissing({
    TransactionFilterSet filters = const TransactionFilterSet(),
    DateTime? exchDate,
  }) => _getConvertedBalance(filters: filters, exchDate: exchDate);

  /// Same as [getTransactionsValueBalance], in other currency than the
  /// preferred one.
  Stream<double> getValueBalanceForTarget({
    TransactionFilterSet filters = const TransactionFilterSet(),
    required String targetCurrency,
    DateTime? exchDate,
  }) => _getConvertedBalance(
    filters: filters,
    targetCurrency: targetCurrency,
    exchDate: exchDate,
  ).map((result) => result.valueSum);

  Stream<TransactionQueryStatResultWithMissing> _getConvertedBalance({
    required TransactionFilterSet filters,
    String? targetCurrency,
    DateTime? exchDate,
  }) => Rx.combineLatest2(
    _countAndSum(_onlyThoseThatCount(filters)),
    exchangeRateService.watchRates(),
    (stats, rates) {
      final balance = rates.convertAll(
        stats.sumByCurrency,
        to: targetCurrency ?? _preferredCurrency,
        date: exchDate,
        source: appStateSettings[SettingKey.preferredRateSource],
        oldestIfMissing: exchDate != null,
      );

      return TransactionQueryStatResultWithMissing(
        numberOfRes: stats.count,
        valueSum: balance.total,
        missingRateCurrencies: balance.missingCurrencies,
      );
    },
  );

  /// Balance of the transactions by currency, without converting anything.
  Stream<Map<String, double>> getTransactionsNativeBalance({
    TransactionFilterSet filters = const TransactionFilterSet(),
  }) => _countAndSum(
    _onlyThoseThatCount(filters),
  ).map((stats) => stats.sumByCurrency);

  /// The pending and voided transactions do not change any balance. The
  /// recurrent rules do not either: each payment is other transaction, created
  /// when the user accepts it.
  TransactionFilterSet _onlyThoseThatCount(TransactionFilterSet filters) =>
      filters.copyWith(
        status: TransactionStatus.getStatusThatCountsForStats(filters.status),
        isRecurrent: filters.isRecurrent ?? false,
      );

  /// Number of transactions, and the balance that they give to the accounts by
  /// currency.
  Stream<({int count, Map<String, double> sumByCurrency})> _countAndSum(
    TransactionFilterSet filters,
  ) {
    /// Whether the side of a transfer that belongs to the account counts
    Expression<bool> accountCounts(Accounts account, Transactions t) =>
        buildDriftExpr([
          if (filters.accountsIDs case final accountsIDs?)
            account.id.isIn(accountsIDs),
          filters.countsForBalance(account, t),
        ]);

    return db
        .countTransactions(
          predicate: filters.toTransactionExpression(),
          originCounts:
              (t, a, accountCurrency, ra, receivingAccountCurrency, c, pc) =>
                  accountCounts(a, t),
          destinyCounts:
              // The query negates it, and does not add the parentheses that it
              // needs with several conditions
              (t, a, accountCurrency, ra, receivingAccountCurrency, c, pc) =>
                  coalesce([accountCounts(ra, t), const Constant(false)]),
        )
        .watch()
        .map((rows) {
          var count = 0;
          final sumByCurrency = <String, double>{};

          void add(String currency, double amount) => sumByCurrency.update(
            currency,
            (sum) => sum + amount,
            ifAbsent: () => amount,
          );

          for (final row in rows) {
            count += row.transactionsNumber;
            add(row.currencyId, row.sumInOrigin);
            add(row.destinyCurrencyId, row.sumInDestiny);
          }

          return (count: count, sumByCurrency: sumByCurrency);
        });
  }

  Stream<MoneyTransaction?> getTransactionById(String id) =>
      getTransactionsFromPredicate(
        predicate:
            (
              transaction,
              account,
              accountCurrency,
              receivingAccount,
              receivingAccountCurrency,
              c,
              p6,
            ) => transaction.id.equals(id),
        limit: 1,
      ).map((transactions) => transactions.firstOrNull);

  Stream<bool> checkIfCreateTransactionIsPossible() {
    return AccountService.instance
        .getAccounts(
          predicate: (acc, curr) => buildDriftExpr([
            acc.type.equalsValue(AccountType.saving).not(),
            acc.closingDate.isNull(),
          ]),
          limit: 1,
        )
        .map((event) => event.isNotEmpty);
  }
}
