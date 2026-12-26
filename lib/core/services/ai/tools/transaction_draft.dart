import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/exchange-rate/exchange_rate_service.dart';
import 'package:nitido/core/extensions/numbers.extensions.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/category/category.dart';

/// A transaction that the AI wants to save, already resolved: the user approves
/// it on the screen, and [transaction] is written as is.
class TransactionDraft {
  const TransactionDraft({
    required this.transaction,
    required this.account,
    required this.saidAmount,
    required this.saidCurrency,
    this.receivingAccount,
    this.category,
  });

  final TransactionInDB transaction;
  final Account account;

  /// (Transfer only) Account that receives the money
  final Account? receivingAccount;

  /// (Income and expense only)
  final Category? category;

  /// What the user said, before converting it to the currency of the account
  final double saidAmount;
  final String saidCurrency;

  bool get isConverted =>
      saidCurrency.toUpperCase() != account.currency.code.toUpperCase();
}

/// Converts an amount that the user said to the currency of the account where
/// it will be saved, or returns `null` if the rate is unknown.
Future<double?> convertToAccountCurrency(
  double amount, {
  required String from,
  required CurrencyInDB to,
  required DateTime date,
}) async {
  if (from.toUpperCase() == to.code.toUpperCase()) return amount;

  final converted = await ExchangeRateService.instance
      .calculateExchangeRate(
        fromCurrency: from,
        toCurrency: to.code,
        amount: amount,
        date: date,
      )
      .first;

  return converted?.roundWithDecimals(to.decimalPlaces);
}
