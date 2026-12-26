import 'package:collection/collection.dart';
import 'package:nitido/app/calculator/models/rate_source.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate_table.dart';
import 'package:nitido/core/services/dolar_api_service.dart';
import 'package:nitido/core/services/rate_providers/rate_source.dart' as db;

/// A rate, and the oldest moment of the ones that it is made of.
typedef CalculatorRate = ({double value, DateTime date});

/// The rates that the calculator uses: the last ones that were downloaded or,
/// when the app has just been opened, the ones that were stored.
class CalculatorRates {
  CalculatorRates(this._table);

  final ExchangeRateTable _table;

  final Map<(String, db.RateSource), CalculatorRate?> _storedCache = {};

  /// How many [to] units one [from] is worth, or `null` if some rate is
  /// unknown. Never take that as a rate of 1.
  ///
  /// [source] can not be the manual one, which does not come from here.
  CalculatorRate? between(String from, String to, RateSource source) {
    switch (source) {
      case RateSource.bcv:
        return _between(from, to, db.RateSource.bcv);
      case RateSource.paralelo:
        return _between(from, to, db.RateSource.paralelo);
      case RateSource.promedio:
        // The average is the one of the bolivars per unit, in both directions
        if (from == 'VES' && to != 'VES') {
          return _inverse(between(to, from, source));
        }

        final bcv = _between(from, to, db.RateSource.bcv);
        final paralelo = _between(from, to, db.RateSource.paralelo);
        if (bcv == null || paralelo == null) return null;

        return (
          value: (bcv.value + paralelo.value) / 2,
          date: _oldest(bcv.date, paralelo.date),
        );
      case RateSource.manual:
        return null;
    }
  }

  CalculatorRate? _between(String from, String to, db.RateSource market) {
    // The bolivar is only needed when it is one of the two
    final rateOf = from == 'VES' || to == 'VES' ? _inBolivars : _inDollars;

    final fromRate = rateOf(from, market);
    final toRate = rateOf(to, market);
    if (fromRate == null || toRate == null) return null;

    return (
      value: fromRate.value / toRate.value,
      date: _oldest(fromRate.date, toRate.date),
    );
  }

  /// Bolivars per unit of [code] in one of the two Venezuelan markets.
  CalculatorRate? _inBolivars(String code, db.RateSource market) {
    if (code == 'VES') return (value: 1, date: DateTime.now());

    final api = DolarApiService.instance;
    final isOfficial = market == db.RateSource.bcv;

    if (code == 'EUR') {
      final euro = _downloaded(
        isOfficial ? api.eurOficialRate : api.eurParaleloRate,
        api.lastEurFetchTime,
      );
      if (euro != null) return euro;
    }

    final dollar =
        _downloaded(
          isOfficial ? api.oficialRate : api.paraleloRate,
          api.lastFetchTime,
        ) ??
        _inverse(_stored('VES', market));
    final dollars = _inDollars(code, market);
    if (dollar == null || dollars == null) return null;

    return (
      value: dollar.value * dollars.value,
      date: _oldest(dollar.date, dollars.date),
    );
  }

  /// Dollars per unit of [code], which is not the bolivar.
  CalculatorRate? _inDollars(String code, db.RateSource market) {
    // USDT is an alias of the dollar
    if (code == 'USD' || code == 'USDT') {
      return (value: 1, date: DateTime.now());
    }

    final stored = _stored(code, market);
    if (code != 'EUR') return stored;

    final api = DolarApiService.instance;
    final value = market == db.RateSource.bcv
        ? api.eurOficialInDollars
        : api.eurParaleloInDollars;
    final date = api.lastPairFetchTime;
    if (value == null || date == null) return stored;

    return stored != null && stored.date.isAfter(date)
        ? stored
        : (value: value, date: date);
  }

  /// The last stored rate of [code] in dollars. Only the bolivar has to be of
  /// that [market]: it is what makes them different.
  CalculatorRate? _stored(String code, db.RateSource market) =>
      _storedCache.putIfAbsent((code, market), () {
        final now = DateTime.now();
        final rate =
            _table
                .ratesOf(code, target: ExchangeRateTable.baseCurrency)
                .firstWhereOrNull(
                  (rate) =>
                      db.RateSource.fromDb(rate.source) == market &&
                      !rate.date.isAfter(now),
                ) ??
            (code == 'VES'
                ? null
                : _table.rateInForce(code, source: market.dbValue));

        return rate == null
            ? null
            : (value: rate.exchangeRate, date: rate.date);
      });

  static CalculatorRate? _downloaded(DolarApiRate? rate, DateTime? date) =>
      rate == null || rate.promedio <= 0 || date == null
      ? null
      : (value: rate.promedio, date: date);

  static CalculatorRate? _inverse(CalculatorRate? rate) =>
      rate == null ? null : (value: 1 / rate.value, date: rate.date);

  static DateTime _oldest(DateTime a, DateTime b) => a.isBefore(b) ? a : b;
}
