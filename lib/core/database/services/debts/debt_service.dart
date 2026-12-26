import 'package:drift/drift.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/exchange-rate/exchange_rate_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/debt/debt.dart';
import 'package:nitido/core/models/debt/debt_direction.enum.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate_table.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:rxdart/rxdart.dart';

class DebtService {
  final AppDB db;

  DebtService._(this.db);
  static final DebtService instance = DebtService._(AppDB.instance);

  Future<int> insertDebt(DebtInDB debt) {
    return db.into(db.debts).insert(debt);
  }

  Future<bool> updateDebt(DebtInDB debt) {
    return db.update(db.debts).replace(debt);
  }

  Future<int> deleteDebt(String debtId) {
    return (db.delete(db.debts)..where((tbl) => tbl.id.equals(debtId))).go();
  }

  Stream<Debt?> getDebtById(String id) {
    return getDebts(
      predicate: (p0, trFilter) => p0.id.equals(id),
      limit: 1,
    ).map((res) => res.firstOrNull);
  }

  /// Money that came in and went out in the transactions of the debt, both as
  /// positive amounts in the currency of the debt.
  ///
  /// Each transaction is converted with the rate of its day: what was paid stays
  /// paid, no matter how much the exchange rate changes later.
  ///
  /// The ones of the accounts hidden by the Hidden Mode are not counted, as in
  /// the list of transactions of the debt.
  Stream<({double income, double expense})> _getMovements(Debt debt) {
    final transactions = db.transactions;
    final accounts = db.accounts;

    final query =
        db.select(transactions).join([
          innerJoin(accounts, accounts.id.equalsExp(transactions.accountID)),
        ])..where(
          transactions.debtId.equals(debt.id) &
              transactions.type.isInValues([
                TransactionType.income,
                TransactionType.expense,
              ]) &
              (transactions.status.isNull() |
                  transactions.status.isNotInValues([
                    TransactionStatus.pending,
                    TransactionStatus.voided,
                  ])),
        );

    return Rx.combineLatest3(
      query.watch(),
      ExchangeRateService.instance.watchRates(),
      HiddenModeService.instance.isLockedStream,
      (rows, rates, _) {
        var income = 0.0;
        var expense = 0.0;

        for (final row in rows) {
          final account = row.readTable(accounts);
          if (HiddenModeService.instance.isHidden(account)) continue;

          final transaction = row.readTable(transactions);
          final value = _convertToDebtCurrency(
            debt,
            transaction,
            account.currencyId,
            rates,
          );

          if (transaction.type == TransactionType.income) {
            income += value;
          } else {
            expense -= value;
          }
        }

        return (income: income, expense: expense);
      },
    );
  }

  double _convertToDebtCurrency(
    Debt debt,
    TransactionInDB transaction,
    String currency,
    ExchangeRateTable rates,
  ) {
    final rateApplied = transaction.exchangeRateApplied;

    // The rate applied counts if it is to the currency of the debt. It may have
    // been saved with another preferred currency than the current one
    if (rateApplied != null &&
        currency != debt.currencyId &&
        transaction.exchangeRateCurrency == debt.currencyId) {
      return transaction.value * rateApplied;
    }

    return rates.convert(
          transaction.value,
          from: currency,
          to: debt.currencyId,
          date: transaction.date,
          source: appStateSettings[SettingKey.preferredRateSource],
          oldestIfMissing: true,
        ) ??
        0;
  }

  /// Gets the total amount of the debt to be fully paid back
  Stream<double> getDebtTotalAmount(
    Debt debt, {
    bool countInitialAmount = true,
  }) => _getMovements(debt).map(
    (movements) =>
        (countInitialAmount ? debt.initialAmount : 0) +
        (debt.type == DebtDirection.lent
            ? movements.expense
            : movements.income),
  );

  /// Gets the remaining amount of the debt in order to be completed/closed.
  Stream<double> getDebtRemainingAmount(Debt debt) =>
      _getMovements(debt).map((movements) {
        final balance = movements.expense - movements.income;

        final remaining =
            debt.initialAmount +
            (debt.type == DebtDirection.lent ? balance : -balance);

        // Less than half a cent is only what was lost when rounding
        return remaining < 0.005 ? 0 : remaining;
      });

  Stream<List<Debt>> getDebts({
    Expression<bool> Function(Debts, Currencies)? predicate,
    OrderBy Function(Debts, Currencies)? orderBy,
    int? limit,
    int? offset,
  }) {
    return db
        .getDebtsWithFullData(
          predicate: predicate,
          orderBy: orderBy,
          limit: (b, trFilter) => Limit(limit ?? -1, offset),
        )
        .watch();
  }

  /// Links an existing transaction to this debt by updating its [debtId] field.
  /// Only the [debtId] column is written; all other transaction data is preserved.
  Future<int> linkTransactionToDebt({
    required String transactionId,
    required String debtId,
  }) {
    return (db.update(db.transactions)
          ..where((tbl) => tbl.id.equals(transactionId)))
        .write(TransactionsCompanion(debtId: Value(debtId)));
  }

  /// Removes the debt link from a transaction by setting its [debtId] to null.
  Future<int> unlinkTransactionFromDebt(String transactionId) {
    return (db.update(db.transactions)
          ..where((tbl) => tbl.id.equals(transactionId)))
        .write(TransactionsCompanion(debtId: Value<String?>(null)));
  }
}
