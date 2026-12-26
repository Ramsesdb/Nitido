import 'package:nitido/app/calculator/models/rate_source.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate_table.dart';
import 'package:nitido/core/services/dolar_api_service.dart';
import 'package:nitido/core/services/rate_providers/rate_source.dart' as db;

/// A rate, and the oldest moment of the ones that it is made of.
typedef CalculatorRate = ({double value, DateTime date});

/// The rates that the calculator uses: the last ones that were downloaded or,
/// when the app has just been opened, the ones that were stored.
class CalculatorRates {
  CalculatorRates(this._stored) {
    final now = DateTime.now();

    // The newest go first
    for (final rate in _stored.ratesOf(
      'VES',
      target: ExchangeRateTable.baseCurrency,
    )) {
      if (rate.date.isAfter(now)) continue;

      _storedDollar.putIfAbsent(
        db.RateSource.fromDb(rate.source),
        () => (value: 1 / rate.exchangeRate, date: rate.date),
      );
    }
  }

  final ExchangeRateTable _stored;

  /// Bolivars per dollar, by the source of the rate.
  final Map<db.RateSource, CalculatorRate> _storedDollar = {};

  /// How many [to] units one [from] is worth, or `null` if some rate is
  /// unknown. Never take that as a rate of 1.
  ///
  /// [source] can not be the manual one, which does not come from here.
  CalculatorRate? between(String from, String to, RateSource source) {
    final fromRate = _bolivarsPer(from, source);
    final toRate = _bolivarsPer(to, source);
    if (fromRate == null || toRate == null) return null;

    return (
      value: fromRate.value / toRate.value,
      date: _oldest(fromRate.date, toRate.date),
    );
  }

  CalculatorRate? _bolivarsPer(String code, RateSource source) {
    switch (source) {
      case RateSource.bcv:
        return _marketRate(code, db.RateSource.bcv);
      case RateSource.paralelo:
        return _marketRate(code, db.RateSource.paralelo);
      case RateSource.promedio:
        final bcv = _marketRate(code, db.RateSource.bcv);
        final paralelo = _marketRate(code, db.RateSource.paralelo);
        if (bcv == null || paralelo == null) return null;

        return (
          value: (bcv.value + paralelo.value) / 2,
          date: _oldest(bcv.date, paralelo.date),
        );
      case RateSource.manual:
        return null;
    }
  }

  /// Bolivars per unit of [code] in one of the two Venezuelan markets.
  CalculatorRate? _marketRate(String code, db.RateSource market) {
    if (code == 'VES') return (value: 1, date: DateTime.now());

    final api = DolarApiService.instance;
    final isOfficial = market == db.RateSource.bcv;

    final dollar =
        _downloaded(isOfficial ? api.oficialRate : api.paraleloRate) ??
        _storedDollar[market];

    // USDT is an alias of the dollar
    if (code == 'USD' || code == 'USDT') return dollar;

    if (code == 'EUR') {
      final euro = _downloaded(
        isOfficial ? api.eurOficialRate : api.eurParaleloRate,
      );
      if (euro != null) return euro;
    }

    final dollars = _stored.marketRate(market, from: code, to: 'USD');
    final date = _stored.rateInForce(code, source: market.dbValue)?.date;
    if (dollar == null || dollars == null || date == null) return null;

    return (value: dollar.value * dollars, date: _oldest(dollar.date, date));
  }

  CalculatorRate? _downloaded(DolarApiRate? rate) {
    final date = DolarApiService.instance.lastFetchTime;
    if (rate == null || rate.promedio <= 0 || date == null) return null;

    return (value: rate.promedio, date: date);
  }

  static DateTime _oldest(DateTime a, DateTime b) => a.isBefore(b) ? a : b;
}
