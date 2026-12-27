import 'package:collection/collection.dart' show DeepCollectionEquality;
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:drift/drift.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/account/balance_correction_service.dart';
import 'package:nitido/core/database/utils/drift_utils.dart';
import 'package:nitido/core/extensions/string.extension.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate_table.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/utils/uuid.dart';

import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';

import '../../../models/transaction/transaction_type.enum.dart';

part 'transaction_filter_set.g.dart';

@CopyWith()
/// A set of filters to apply to transactions queries
class TransactionFilterSet {
  /// Accounts that this filter contains. Will be null if this filter is not in use, or if all accounts are selected
  final Iterable<String>? accountsIDs;

  /// Accounts whose transactions should be excluded from the results. Unlike
  /// [accountsIDs] this filter applies with AND semantics to **both sides** of
  /// a transfer: a transaction is discarded if either its origin account or
  /// its receiving account appears in this set. Used by Hidden Mode to hide
  /// every transaction/transfer that touches a saving account while the app
  /// is locked.
  final Iterable<String>? excludeAccountsIDs;

  final bool includeReceivingAccountsInAccountFilters;

  /// Categories that this filter contains. Will be null if this filter is not in use, or if all categories are selected
  final Iterable<String>? categoriesIds;

  /// If we specify a categories filter, return the transactions within a subcategory which parent is on the list
  ///
  /// Defaults to `false`
  final bool includeParentCategoriesInSearch;

  final List<TransactionStatus?>? status;

  final DateTime? minDate;
  final DateTime? maxDate;

  final String? searchValue;

  final List<TransactionType>? transactionTypes;
  final bool? isRecurrent;

  final double? minValue;
  final double? maxValue;

  final Iterable<String?>? tagsIDs;

  /// Filter transactions that belong to a specific debt
  final String? debtId;

  /// Exclude transactions that belong to a specific debt (useful when linking new transactions)
  final String? excludeDebtId;

  /// Runtime-only flag: when true, the transactions previous to the
  /// `trackedSince` of an account do not count for its balance, because its
  /// initial balance already has them. Stats/reporting queries keep this as
  /// false so that historical data remains visible in aggregates.
  ///
  /// Not persisted: intentionally excluded from [fromDB]/[toDBModel].
  final bool respectTrackedSince;

  /// Runtime-only flag, for the balances too: what is dated at or before the
  /// balance correction of an account that counts at [maxDate] is already in
  /// it. Stats keep it as false, like [respectTrackedSince].
  final bool respectCorrections;

  /// When true, leaves out the transactions of the future.
  ///
  /// Unlike [maxDate], the current moment is not fixed when creating the
  /// filter. A stream that uses it also gets the transactions added later.
  ///
  /// Not persisted, like [respectTrackedSince].
  final bool untilNow;

  const TransactionFilterSet({
    this.minDate,
    this.maxDate,
    this.searchValue,
    this.includeParentCategoriesInSearch = false,
    this.includeReceivingAccountsInAccountFilters = true,
    this.minValue,
    this.maxValue,
    this.transactionTypes,
    this.isRecurrent,
    this.accountsIDs,
    this.excludeAccountsIDs,
    this.categoriesIds,
    this.status,
    this.tagsIDs,
    this.debtId,
    this.excludeDebtId,
    this.respectTrackedSince = false,
    this.respectCorrections = false,
    this.untilNow = false,
  });

  /// Factory constructor to create a [TransactionFilterSet] from a [TransactionFilterSetInDB]
  factory TransactionFilterSet.fromDB(TransactionFilterSetInDB dbModel) {
    return TransactionFilterSet(
      minDate: dbModel.minDate,
      maxDate: dbModel.maxDate,
      searchValue: dbModel.searchValue,
      minValue: dbModel.minValue,
      maxValue: dbModel.maxValue,
      transactionTypes: dbModel.transactionTypes,
      accountsIDs: dbModel.accountsIDs,
      categoriesIds: dbModel.categoriesIds,
      status: dbModel.status,
      tagsIDs: dbModel.tagsIDs,
    );
  }

  TransactionFilterSetInDB toDBModel({String? id}) {
    return TransactionFilterSetInDB(
      id: id ?? generateUUID(),
      minDate: minDate,
      maxDate: maxDate,
      searchValue: searchValue,
      minValue: minValue,
      maxValue: maxValue,
      transactionTypes: transactionTypes,
      accountsIDs: accountsIDs?.toList(),
      categoriesIds: categoriesIds?.toList(),
      status: status,
      tagsIDs: tagsIDs?.toList(),
    );
  }

  bool get hasFilter => [
    minDate,
    maxDate,
    searchValue?.trim().nullIfEmpty(),
    minValue,
    maxValue,
    transactionTypes,
    isRecurrent,
    accountsIDs,
    // excludeAccountsIDs is deliberately omitted here: it's an internal filter
    // driven by Hidden Mode, not a user-visible one. Counting it would light
    // up the FilterRowIndicator chip even though the user never chose it.
    categoriesIds,
    status,
    tagsIDs,
    debtId,
    excludeDebtId,
  ].any((element) => element != null);

  Stream<List<Account>> accounts() => accountsIDs != null
      ? AccountService.instance.getAccounts(
          predicate: (acc, curr) => acc.id.isIn(accountsIDs!),
        )
      : AccountService.instance.getAccounts();

  Expression<bool> Function(
    Transactions transaction,
    Accounts account,
    Currencies accountCurrency,
    Accounts receivingAccount,
    Currencies receivingAccountCurrency,
    Categories c,
    Categories,
  )?
  toTransactionExpression({
    Iterable<Expression<bool>> Function(
      Transactions transaction,
      Accounts account,
      Currencies accountCurrency,
      Accounts receivingAccount,
      Currencies receivingAccountCurrency,
      Categories c,
      Categories,
    )?
    extraFilters,
  }) {
    return (
      transaction,
      account,
      accountCurrency,
      receivingAccount,
      receivingAccountCurrency,
      c,
      p6,
    ) {
      return buildDriftExpr([
        if (tagsIDs != null)
          CustomExpression(
            "t.id IN (SELECT transactionID FROM transactionTags WHERE tagID IN (${tagsIDs!.where((element) => element != null).map((s) => "'$s'").join(', ')})) ${tagsIDs!.any((element) => element == null) ? 'OR t.id NOT IN (SELECT transactionID FROM transactionTags)' : ''}",
          ),

        if (maxValue != null) _hasAmount('<= $maxValue'),
        if (minValue != null) _hasAmount('>= $minValue'),

        // Transaction types:
        if (transactionTypes != null)
          transaction.type.isInValues(transactionTypes!),

        // Is recurrent:
        if (isRecurrent == false) transaction.intervalPeriod.isNull(),
        if (isRecurrent == true) transaction.intervalPeriod.isNotNull(),

        // Other filters:
        if (searchValue != null && searchValue!.isNotEmpty)
          (transaction.notes.contains(searchValue!) |
              transaction.title.contains(searchValue!) |
              c.name.contains(searchValue!)),
        if (minDate != null) transaction.date.isBiggerOrEqualValue(minDate!),
        if (maxDate != null) transaction.date.isSmallerThanValue(maxDate!),
        if (untilNow) transaction.date.isSmallerOrEqual(currentMoment),
        if (accountsIDs != null && !includeReceivingAccountsInAccountFilters)
          transaction.accountID.isIn(accountsIDs!),
        if (accountsIDs != null && includeReceivingAccountsInAccountFilters)
          transaction.accountID.isIn(accountsIDs!) |
              transaction.receivingAccountID.isIn(accountsIDs!),
        // Exclude transactions that touch any account in [excludeAccountsIDs].
        // For transfers this must gate **both** sides (AND), otherwise a
        // transfer from a visible account into a hidden saving would leak. A
        // normal transaction has receivingAccountID = NULL, so the right-hand
        // side short-circuits to true and only accountID is checked.
        if (excludeAccountsIDs != null && excludeAccountsIDs!.isNotEmpty)
          transaction.accountID.isIn(excludeAccountsIDs!).not() &
              (transaction.receivingAccountID.isNull() |
                  transaction.receivingAccountID
                      .isIn(excludeAccountsIDs!)
                      .not()),
        if (categoriesIds != null && includeParentCategoriesInSearch)
          transaction.categoryID.isIn(categoriesIds!) |
              c.parentCategoryID.isIn(categoriesIds!),
        if (categoriesIds != null && !includeParentCategoriesInSearch)
          transaction.categoryID.isIn(categoriesIds!),
        // Status filter. Defensive against NULL status rows: SQL `IN (...)`
        // never matches NULL, so if the caller explicitly passed `null` inside
        // the list (representing the "no status" bucket) we also include rows
        // where status IS NULL. This protects us from edge cases where a
        // transaction slips through without a status being assigned (see v26
        // backfill migration and the proposal_review / import_csv fixes).
        if (status != null)
          () {
            final nonNullStatuses = status!
                .whereType<TransactionStatus>()
                .toList();
            final includeNull = status!.any((s) => s == null);
            if (nonNullStatuses.isEmpty && includeNull) {
              return transaction.status.isNull();
            }
            if (includeNull) {
              return transaction.status.isInValues(nonNullStatuses) |
                  transaction.status.isNull();
            }
            return transaction.status.isInValues(nonNullStatuses);
          }(),
        if (debtId != null) transaction.debtId.equals(debtId!),
        if (excludeDebtId != null)
          (transaction.debtId.isNull() |
              transaction.debtId.equals(excludeDebtId!).not()),
        // A transfer can count for only one of its accounts. The other side is
        // left out when adding the amounts.
        if (respectTrackedSince || respectCorrections)
          countsForBalance(account, transaction) |
              (receivingAccount.id.isNotNull() &
                  countsForBalance(receivingAccount, transaction)),
        if (extraFilters != null)
          buildDriftExpr(
            extraFilters(
              transaction,
              account,
              accountCurrency,
              receivingAccount,
              receivingAccountCurrency,
              c,
              p6,
            ).toList(),
          ),
      ]);
    };
  }

  /// Whether [transaction] counts for the balance of [account], its only one or
  /// one of the two of a transfer. See [respectTrackedSince] and
  /// [respectCorrections].
  Expression<bool> countsForBalance(
    Accounts account,
    Transactions transaction,
  ) => buildDriftExpr([
    // Not previous to the period in which the user tracks the account
    if (respectTrackedSince)
      account.trackedSince.isNull() |
          transaction.date.isBiggerOrEqual(account.trackedSince),
    if (respectCorrections) _isAfterCorrection(account, transaction),
  ]);

  /// Whether no correction of [account] has the [transaction].
  Expression<bool> _isAfterCorrection(
    Accounts account,
    Transactions transaction,
  ) {
    final db = AppDB.instance;
    final corrections = db.balanceCorrections;
    final until = correctionsUntil(maxDate);

    return notExistsQuery(
      db.selectOnly(corrections)
        ..addColumns([corrections.id])
        ..where(
          buildDriftExpr([
            corrections.accountID.equalsExp(account.id),
            corrections.date.isBiggerOrEqual(transaction.date),
            if (until != null) corrections.date.isSmallerOrEqualValue(until),
          ]),
        ),
    );
  }

  /// Compares the amount in the preferred currency. It is converted with the
  /// rate applied to the transaction if it is to that currency, or with the
  /// current one: the imported transactions do not have it, and in a transfer it
  /// is the rate between both accounts.
  Expression<bool> _hasAmount(String condition) {
    final preferredCurrency =
        "'${appStateSettings[SettingKey.preferredCurrency] ?? ExchangeRateTable.baseCurrency}'";
    final preferredSource =
        "'${appStateSettings[SettingKey.preferredRateSource] ?? 'bcv'}'";

    // A rate in another currency needs the one of that currency too
    String valueInBase(String currency) =>
        "(CASE $currency WHEN '${ExchangeRateTable.baseCurrency}' THEN 1.0 "
        'ELSE (SELECT r.exchangeRate * CASE WHEN r.exchangeRateCurrency IS NULL '
        'THEN 1.0 ELSE (SELECT exchangeRate FROM exchangeRates '
        'WHERE currencyCode = r.exchangeRateCurrency '
        'AND exchangeRateCurrency IS NULL ORDER BY date DESC LIMIT 1) END '
        'FROM exchangeRates r WHERE r.currencyCode = $currency '
        'ORDER BY r.source = $preferredSource DESC, r.date DESC LIMIT 1) END)';

    return CustomExpression(
      '(ABS(t.value * CASE WHEN a.currencyId = $preferredCurrency THEN 1.0 '
      "ELSE COALESCE(CASE WHEN t.type <> 'T' "
      'AND t.exchangeRateCurrency = $preferredCurrency '
      'THEN t.exchangeRateApplied END, '
      '${valueInBase('a.currencyId')} / ${valueInBase(preferredCurrency)}) '
      'END) $condition)',
      watchedTables: [AppDB.instance.exchangeRates],
    );
  }

  List<Object?> get _props => [
    accountsIDs?.toList(),
    excludeAccountsIDs?.toList(),
    includeReceivingAccountsInAccountFilters,
    categoriesIds?.toList(),
    includeParentCategoriesInSearch,
    status,
    minDate,
    maxDate,
    searchValue,
    transactionTypes,
    isRecurrent,
    minValue,
    maxValue,
    tagsIDs?.toList(),
    debtId,
    excludeDebtId,
    respectTrackedSince,
    respectCorrections,
    untilNow,
  ];

  @override
  bool operator ==(Object other) =>
      other is TransactionFilterSet &&
      const DeepCollectionEquality().equals(_props, other._props);

  @override
  int get hashCode => const DeepCollectionEquality().hash(_props);

  @override
  String toString() {
    return 'TransactionFilterSet(accountsIDs: $accountsIDs, excludeAccountsIDs: $excludeAccountsIDs, categoriesIds: $categoriesIds, includeParentCategoriesInSearch: $includeParentCategoriesInSearch, status: $status, minDate: $minDate, maxDate: $maxDate, searchValue: $searchValue, transactionTypes: $transactionTypes, isRecurrent: $isRecurrent, minValue: $minValue, maxValue: $maxValue, tagsIDs: $tagsIDs, respectTrackedSince: $respectTrackedSince, respectCorrections: $respectCorrections, untilNow: $untilNow)';
  }
}
