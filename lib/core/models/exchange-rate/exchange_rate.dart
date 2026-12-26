import 'package:intl/intl.dart';
import 'package:nitido/core/database/app_db.dart';

class ExchangeRate extends ExchangeRateInDB {
  CurrencyInDB currency;

  ExchangeRate({
    required super.id,
    required super.date,
    required this.currency,
    required super.exchangeRate,
    super.source,
  }) : super(currencyCode: currency.code);
}

/// Writes a rate the way people say it: "1 USD = 500.00 VES", and not
/// "1 VES = 0.002 USD".
///
/// [rate] is how many [to] units one [from] unit is worth.
String formatRate(double rate, {required String from, required String to}) {
  if (rate > 0 && isEasierInverted(rate, from: from)) {
    (rate, from, to) = (1 / rate, to, from);
  }

  return '1 $from = ${NumberFormat('#,##0.00##').format(rate)} $to';
}

/// Whether people say how many units of [from] the other currency is worth,
/// instead of how much one unit of [from] is worth.
///
/// Without a [rate] it is a guess: almost every currency is worth less than the
/// main ones.
bool isEasierInverted(double? rate, {required String from}) =>
    rate != null && rate > 0
    ? rate < 1
    : !const {'USD', 'EUR', 'GBP', 'BTC', 'ETH', 'USDT'}.contains(from);
