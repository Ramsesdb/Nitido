import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/balance_correction_service.dart';
import 'package:nitido/core/database/services/exchange-rate/exchange_rate_service.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/database/utils/drift_utils.dart';
import 'package:nitido/core/extensions/numbers.extensions.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate_table.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:rxdart/rxdart.dart';

import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/services/attachments/attachments_service.dart';

enum AccountDataFilter { income, expense, balance }

class AccountService {
  final AppDB db;

  AccountService._(this.db);
  static final AccountService instance = AccountService._(AppDB.instance);

  Future<int> insertAccount(AccountInDB account) =>
      db.into(db.accounts).insert(account);

  Future<bool> updateAccount(AccountInDB account) =>
      db.update(db.accounts).replace(account);

  Future<int> deleteAccount(String accountId) async {
    final toReturn = await (db.delete(
      db.accounts,
    )..where((tbl) => tbl.id.equals(accountId))).go();
    await AttachmentsService.instance.cleanUpDeletedOwners();
    return toReturn;
  }

  Stream<List<Account>> getAccounts({
    Expression<bool> Function(Accounts acc, Currencies curr)? predicate,
    OrderBy Function(Accounts acc, Currencies curr)? orderBy,
    int? limit,
    int? offset,
  }) {
    return db
        .getAccountsWithFullData(
          predicate: predicate,
          orderBy:
              orderBy ??
              (acc, curr) => OrderBy([OrderingTerm.asc(acc.displayOrder)]),
          limit: (a, currency) => Limit(limit ?? -1, offset),
        )
        .watch();
  }

  Stream<Account?> getAccountById(String id) {
    return getAccounts(
      predicate: (a, c) => a.id.equals(id),
      limit: 1,
    ).map((res) => res.firstOrNull);
  }

  /// The balances that the transactions are added to, by currency: the one of
  /// the last correction of each account or, without it, its initial one. The
  /// accounts opened after [date] (now by default) do not have any money yet.
  Stream<Map<String, double>> _getInitialBalances({
    required Iterable<String>? accountIds,
    required DateTime? date,
  }) {
    final corrections = db.balanceCorrections;
    final until = correctionsUntil(date);
    final corrected = subqueryExpression<double>(
      db.selectOnly(corrections)
        ..addColumns([corrections.balance])
        ..where(
          buildDriftExpr([
            corrections.accountID.equalsExp(db.accounts.id),
            if (until != null) corrections.date.isSmallerOrEqualValue(until),
          ]),
        )
        ..orderBy([
          OrderingTerm.desc(corrections.date.julianday),
          OrderingTerm.desc(corrections.id),
        ])
        ..limit(1),
    );
    final sum = coalesce([corrected, db.accounts.iniValue]).sum();

    final query = db.selectOnly(db.accounts)
      ..addColumns([db.accounts.currencyId, sum])
      ..where(
        db.accounts.date.isSmallerOrEqual(
          date != null ? Variable(date) : currentMoment,
        ),
      )
      ..groupBy([db.accounts.currencyId]);

    if (accountIds != null) {
      query.where(db.accounts.id.isIn(accountIds));
    }

    return query.watch().map(
      (rows) => {
        for (final row in rows)
          row.read(db.accounts.currencyId)!: row.read(sum) ?? 0,
      },
    );
  }

  /// The money of some accounts by currency, without converting anything. See
  /// [getAccountsMoney] for the params.
  ///
  /// It takes the same two queries for one account than for all of them, so
  /// use it to get a total instead of adding the money of each account.
  Stream<Map<String, double>> getNativeBalances({
    Iterable<String>? accountIds,
    DateTime? date,
    TransactionFilterSet trFilters = const TransactionFilterSet(),
  }) => _getBalanceByCurrency(
    accountIds: accountIds,
    date: date,
    trFilters: trFilters.copyWith(respectTrackedSince: true),
  );

  /// Adds to the [_getInitialBalances] the transactions of each currency.
  Stream<Map<String, double>> _getBalanceByCurrency({
    required Iterable<String>? accountIds,
    required DateTime? date,
    required TransactionFilterSet trFilters,
  }) {
    return Rx.combineLatest2(
      _getInitialBalances(accountIds: accountIds, date: date),
      TransactionService.instance.getTransactionsNativeBalance(
        filters: trFilters.copyWith(
          accountsIDs: accountIds,
          maxDate: date,
          untilNow: date == null,
          respectCorrections: true,
        ),
      ),
      (initial, transactions) =>
          mergeMaps(initial, transactions, value: (a, b) => a + b).map(
            // Without the dust of the sum, an empty currency is exactly zero
            (currency, money) => MapEntry(currency, money.roundWithDecimals(8)),
          ),
    );
  }

  /// Converts the balance of each currency once everything is added, so all of
  /// it uses the same exchange rate.
  Stream<double> _getBalance({
    required Iterable<String>? accountIds,
    required DateTime? date,
    required TransactionFilterSet trFilters,
    required bool convertToPreferredCurrency,
  }) {
    final balanceByCurrency = _getBalanceByCurrency(
      accountIds: accountIds,
      date: date,
      trFilters: trFilters,
    );

    if (!convertToPreferredCurrency) {
      return balanceByCurrency.map(
        (balance) => balance.values.sum.roundWithDecimals(8),
      );
    }

    return Rx.combineLatest2(
      balanceByCurrency,
      ExchangeRateService.instance.watchRates(),
      (balance, rates) => rates
          .convertAll(
            balance,
            to:
                appStateSettings[SettingKey.preferredCurrency] ??
                ExchangeRateTable.baseCurrency,
            source: appStateSettings[SettingKey.preferredRateSource],
            date: date,
            oldestIfMissing: date != null,
          )
          .total
          .roundWithDecimals(8),
    );
  }

  /// Get the amount of money that an account has in a certain period of time,
  /// specified in the [date] param. If the [date] param is null, it will return
  /// the money of the account right now.
  ///
  /// You can add filters for the transactions that will be taken into account to calculate
  /// this balance, via the [trFilters] param.
  ///
  /// By default, the returned amount will be in the account currency. When
  /// converted to the preferred one, it uses the exchange rate of that [date].
  ///
  /// Example:
  ///
  /// ```dart
  /// final account = Account(/*....*/)
  ///
  /// final moneyStream = getAccountMoney(
  ///   account: account,
  ///   date: DateTime.now(),
  ///   convertToPreferredCurrency: true,
  /// );
  ///
  /// moneyStream.listen((money) {
  ///   Logger.printDebug('Money: \$\${money.toStringAsFixed(2)}');
  /// });
  /// ```
  Stream<double> getAccountMoney({
    required Account account,
    DateTime? date,
    TransactionFilterSet trFilters = const TransactionFilterSet(),
    bool convertToPreferredCurrency = false,
  }) {
    return getAccountsMoney(
      accountIds: [account.id],
      date: date,
      trFilters: trFilters,
      convertToPreferredCurrency: convertToPreferredCurrency,
    ).map(
      (balance) => convertToPreferredCurrency
          ? balance
          : balance.roundWithDecimals(account.currency.decimalPlaces),
    );
  }

  /// Get the amount of money that some accounts have in a certain period of time,
  /// specified in the [date] param. If the [date] param is null, it will return
  /// the money of the account right now.
  ///
  /// If the [accountIds] param is not specified, the function will return the money of
  /// all the user accounts (closed or not).
  ///
  /// You can add filters for the transactions that will be taken into account to calculate
  /// this balance, via the [trFilters] param. We will overwrite the accountsIds and the maxDate
  /// param of this filter, based on the other params in this func.
  Stream<double> getAccountsMoney({
    Iterable<String>? accountIds,
    DateTime? date,
    TransactionFilterSet trFilters = const TransactionFilterSet(),
    bool convertToPreferredCurrency = true,
  }) {
    return _getBalance(
      accountIds: accountIds,
      date: date,
      // Exclude pre-tracking transactions from the balance.
      // See account.trackedSince / `account-pre-tracking-period`.
      trFilters: trFilters.copyWith(respectTrackedSince: true),
      convertToPreferredCurrency: convertToPreferredCurrency,
    );
  }

  /// Returns a stream of a double, representing the variation in money for a list of accounts between two dates.
  ///
  /// It is `double.nan` when there was no money at the beginning, since there is
  /// nothing to compare with, or when a balance was corrected between the dates:
  /// that difference is not money that was earned or spent.
  ///
  /// If the user does not provide a value for endDate, the function sets it to the
  /// current date. If the user does not provide a value for startDate, the function
  /// sets it to the minimum date in the list of accounts.
  ///
  /// You can add filters for the transactions that will be taken into account to calculate
  /// this value, via the [trFilters] param. We will overwrite the accountsIds
  /// param of this filter, based on the param in this func.
  Stream<double> getAccountsMoneyVariation({
    required List<Account> accounts,
    DateTime? startDate,
    DateTime? endDate,
    TransactionFilterSet trFilters = const TransactionFilterSet(),
    bool convertToPreferredCurrency = true,
  }) {
    if (accounts.isEmpty) return Stream.value(0);

    final from = startDate ?? accounts.map((e) => e.date).min;

    Stream<double> balanceOn(DateTime? date) => getAccountsMoney(
      accountIds: accounts.map((e) => e.id),
      date: date,
      trFilters: trFilters,
      convertToPreferredCurrency: convertToPreferredCurrency,
    );

    return Rx.combineLatest3(
      balanceOn(from),
      balanceOn(endDate),
      BalanceCorrectionService.instance.watchAnyBetween(
        accounts.map((e) => e.id),
        from,
        endDate,
      ),
      (start, end, isCorrected) {
        if (isCorrected) return double.nan;
        if (start.abs() < 1e-8) return end.abs() < 1e-8 ? 0 : double.nan;

        return (end - start) / start.abs();
      },
    );
  }

  /// Preview-only variant of [getAccountsMoney] that simulates what the
  /// balance of a single account would look like if its `trackedSince`
  /// column had the value [simulatedTrackedSince], **without persisting**
  /// that change in the database.
  ///
  /// The transactions before [simulatedTrackedSince] do not count, and without
  /// it all of them do.
  Stream<double> getAccountsMoneyPreview({
    required String accountId,
    required DateTime? simulatedTrackedSince,
    bool convertToPreferredCurrency = true,
  }) => _getBalance(
    accountIds: [accountId],
    date: null,
    trFilters: TransactionFilterSet(minDate: simulatedTrackedSince),
    convertToPreferredCurrency: convertToPreferredCurrency,
  );
}
