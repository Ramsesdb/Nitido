import 'package:collection/collection.dart';
import 'package:drift/drift.dart' show Value;
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/extensions/numbers.extensions.dart';
import 'package:nitido/core/services/rate_providers/rate_source.dart';

/// Every exchange rate of the user, ready to convert between any currencies.
///
/// A rate always says how many US dollars one unit of its currency is worth,
/// whatever the preferred currency of the user is. Changing the preferred
/// currency does not touch the rates, and the rate between two currencies is
/// just a division.
class ExchangeRateTable {
  static const baseCurrency = 'USD';
  static const _bolivar = 'VES';

  final Map<String, Map<RateSource, _RateSeries>> _rates = {};

  ExchangeRateTable(Iterable<ExchangeRateInDB> rates) {
    final valid = rates.where((rate) => rate.exchangeRate > 0).toList();
    final inDollars = [
      for (final rate in valid)
        if (rate.exchangeRateCurrency == null) rate,
    ];
    _fill(inDollars);

    // The others are in another currency. They count once it has a rate
    if (inDollars.length == valid.length) return;

    final converted = [
      for (final rate in valid)
        if (rate.exchangeRateCurrency case final currency?)
          if (rateInForce(
                currency,
                date: rate.date,
                source: rate.source,
                oldestIfMissing: true,
              )
              case final currencyRate?)
            rate.copyWith(
              exchangeRate: rate.exchangeRate * currencyRate.exchangeRate,
              exchangeRateCurrency: const Value(null),
            ),
    ];

    _rates.clear();
    _fill([...inDollars, ...converted]);
  }

  void _fill(List<ExchangeRateInDB> rates) {
    for (final rate in rates.toList()..sort(_byDate)) {
      _rates
          .putIfAbsent(rate.currencyCode.toUpperCase(), () => {})
          .putIfAbsent(RateSource.fromDb(rate.source), _RateSeries.new)
          .add(rate);
    }
  }

  /// Currencies that have at least one rate. The base one is never here.
  Iterable<String> get currencies => _rates.keys;

  /// The rate of [currency] in force on the day of [date] (today by default).
  ///
  /// A rate is in force from its day until a newer one comes. When a day has
  /// several, the one that the user typed goes first, then the one of the
  /// preferred [source] and then the rest.
  ///
  /// The other Venezuelan market is not an alternative to the preferred one,
  /// so it is only used when there is nothing else.
  ///
  /// With [oldestIfMissing], the days before the first rate use that one.
  ExchangeRateInDB? rateInForce(
    String currency, {
    DateTime? date,
    String? source,
    bool oldestIfMissing = false,
  }) {
    final series = _rates[currency.toUpperCase()];
    if (series == null) return null;

    final day = _localDay(date ?? DateTime.now());

    var candidates = [
      for (final MapEntry(key: source, value: rates) in series.entries)
        if (rates.lastIndexUntil(day) case final index when index >= 0)
          (source: source, day: rates.days[index], rate: rates.rates[index]),
    ];

    if (candidates.isEmpty && oldestIfMissing) {
      candidates = [
        for (final MapEntry(key: source, value: rates) in series.entries)
          (source: source, day: rates.days.first, rate: rates.rates.first),
      ];
    }

    if (candidates.isEmpty) return null;

    final preferred = RateSource.fromDb(source ?? RateSource.bcv.dbValue);

    int priority(RateSource source) => source == RateSource.manual
        ? 0
        : source == preferred
        ? 1
        : 2;

    return candidates.reduce((a, b) {
      final order = [
        _isOtherMarket(
          a.source,
          preferred,
        ).compareTo(_isOtherMarket(b.source, preferred)),
        (day - a.day).abs().compareTo((day - b.day).abs()),
        priority(a.source).compareTo(priority(b.source)),
        a.source.index.compareTo(b.source.index),
      ].firstWhere((order) => order != 0, orElse: () => 0);

      return order <= 0 ? a : b;
    }).rate;
  }

  /// Convert [amount] with the rates in force on [date]. See [rateInForce].
  ///
  /// Returns `null` when the rate of any of the currencies is unknown. Never
  /// take it as a rate of 1: 1 VES is not 1 USD.
  double? convert(
    num amount, {
    required String from,
    required String to,
    DateTime? date,
    String? source,
    bool oldestIfMissing = false,
  }) {
    if (from.toUpperCase() == to.toUpperCase()) return amount.toDouble();

    double? valueInBase(String currency) =>
        currency.toUpperCase() == baseCurrency
        ? 1
        : rateInForce(
            currency,
            date: date,
            source: source,
            oldestIfMissing: oldestIfMissing,
          )?.exchangeRate;

    final fromValue = valueInBase(from);
    final toValue = valueInBase(to);

    if (fromValue == null || toValue == null) return null;

    return amount * fromValue / toValue;
  }

  /// How much one [from] unit is worth in [to] in one of the two Venezuelan
  /// markets, or `null` if the app does not have its price of the bolivar.
  double? marketRate(
    RateSource market, {
    required String from,
    required String to,
    DateTime? date,
  }) {
    double? valueInBase(String currency) {
      final code = currency.toUpperCase();
      if (code == baseCurrency) return 1;

      final rates = _rates[code]?[market];
      final index = rates?.lastIndexUntil(_localDay(date ?? DateTime.now()));

      if (rates != null && index != null && index >= 0) {
        return rates.rates[index].exchangeRate;
      }

      // The bolivar is what makes the markets different
      return code == _bolivar
          ? null
          : rateInForce(code, date: date, source: market.dbValue)?.exchangeRate;
    }

    final fromValue = valueInBase(from);
    final toValue = valueInBase(to);

    return fromValue == null || toValue == null ? null : fromValue / toValue;
  }

  /// [amount] in the currency [to], rounded to its decimals. The [source] is the
  /// market that was agreed: when its rate is unknown it returns null, never the
  /// amount with the rate of the other one.
  double? convertFixed(
    double amount, {
    required String from,
    required CurrencyInDB to,
    String? source,
    DateTime? date,
  }) {
    final market = source == null ? null : RateSource.fromDb(source);
    final rate = market != null && market.isVenezuelanMarket
        ? marketRate(market, from: from, to: to.code, date: date)
        : convert(1, from: from, to: to.code, date: date);

    return rate == null
        ? null
        : (amount * rate).roundWithDecimals(to.decimalPlaces);
  }

  /// How much one [from] unit is worth in [to], by where the rate comes from.
  ///
  /// The first one is the rate that the app uses, the one of [convert]. When
  /// there are bolivars, the ones of both markets come too.
  Map<RateSource, double> ratesBetween(
    String from,
    String to, {
    DateTime? date,
    String? source,
  }) {
    if (from.toUpperCase() == to.toUpperCase()) return const {};

    final value = convert(
      1,
      from: from,
      to: to,
      date: date,
      source: source,
      oldestIfMissing: true,
    );
    if (value == null) return const {};

    final usedSources = [
      for (final currency in [from, to])
        if (rateInForce(
              currency,
              date: date,
              source: source,
              oldestIfMissing: true,
            )
            case final rate?)
          RateSource.fromDb(rate.source),
    ];

    final hasBolivars = [from, to].any((c) => c.toUpperCase() == _bolivar);

    final result = {
      usedSources.contains(RateSource.manual)
              ? RateSource.manual
              : usedSources.firstWhere(
                  (source) => !hasBolivars || source.isVenezuelanMarket,
                  orElse: () => usedSources.first,
                ):
          value,
    };

    if (hasBolivars) {
      for (final market in [RateSource.bcv, RateSource.paralelo]) {
        final rate = marketRate(market, from: from, to: to, date: date);
        if (rate != null) result.putIfAbsent(market, () => rate);
      }
    }

    return result;
  }

  /// Convert and add [amounts], given by currency. See [rateInForce].
  ///
  /// The ones without a known rate are left out of the total, and their
  /// currencies returned to be able to warn the user.
  ({double total, Set<String> missingCurrencies}) convertAll(
    Map<String, double> amounts, {
    required String to,
    DateTime? date,
    String? source,
    bool oldestIfMissing = false,
  }) {
    var total = 0.0;
    final missingCurrencies = <String>{};

    for (final MapEntry(key: currency, value: amount) in amounts.entries) {
      final converted = convert(
        amount,
        from: currency,
        to: to,
        date: date,
        source: source,
        oldestIfMissing: oldestIfMissing,
      );

      if (converted != null) {
        total += converted;
      } else if (amount != 0) {
        missingCurrencies.add(currency.toUpperCase());
      }
    }

    return (total: total, missingCurrencies: missingCurrencies);
  }

  /// All the rates of [currency] given as units of [target], newest first.
  ///
  /// They keep the id of the stored rate that they come from. The ones of the
  /// base currency come from the rates of [target].
  List<ExchangeRateInDB> ratesOf(
    String currency, {
    required String target,
    String? source,
  }) => [
    for (final rates in _seriesBetween(currency, target))
      for (final rate in rates.rates)
        ?_against(target, rate, currency: currency, source: source),
  ]..sort((a, b) => _byDate(b, a));

  /// The newest rates of [currency] given as units of [target]: the ones of
  /// the last day that has any, one for each source.
  List<ExchangeRateInDB> latestRatesOf(
    String currency, {
    required String target,
    String? source,
  }) {
    final series = _seriesBetween(currency, target);
    if (series.isEmpty) return [];

    final lastDay = series.map((rates) => rates.days.last).max;

    return [
      for (final rates in series)
        if (rates.days.last == lastDay)
          ?_against(
            target,
            rates.rates.last,
            currency: currency,
            source: source,
          ),
    ];
  }

  /// The stored rates that say how many [target] units [currency] is worth.
  Iterable<_RateSeries> _seriesBetween(String currency, String target) {
    final code = currency.toUpperCase();
    if (code == target.toUpperCase()) return const [];

    return _rates[code == baseCurrency ? target.toUpperCase() : code]?.values ??
        const [];
  }

  ExchangeRateInDB? _against(
    String target,
    ExchangeRateInDB rate, {
    required String currency,
    required String? source,
  }) {
    final code = currency.toUpperCase();
    final rateSource = RateSource.fromDb(rate.source);

    final value = code == baseCurrency
        ? 1 / rate.exchangeRate
        : convert(
            rate.exchangeRate,
            from: baseCurrency,
            to: target,
            date: rate.date,
            source: rateSource.isVenezuelanMarket ? rateSource.dbValue : source,
            oldestIfMissing: true,
          );

    return value == null
        ? null
        : rate.copyWith(currencyCode: code, exchangeRate: value);
  }

  static int _byDate(ExchangeRateInDB a, ExchangeRateInDB b) =>
      a.date.compareTo(b.date);

  static int _isOtherMarket(RateSource source, RateSource preferred) =>
      source.isVenezuelanMarket && source != preferred ? 1 : 0;
}

/// The rates of a currency that come from the same source, the oldest first.
class _RateSeries {
  final List<ExchangeRateInDB> rates = [];
  final List<int> days = [];

  void add(ExchangeRateInDB rate) {
    rates.add(rate);
    days.add(_localDay(rate.date));
  }

  /// Index of the last rate until [day], or -1 when all of them are later.
  int lastIndexUntil(int day) {
    var low = 0;
    var high = days.length;

    while (low < high) {
      final middle = (low + high) ~/ 2;

      if (days[middle] <= day) {
        low = middle + 1;
      } else {
        high = middle;
      }
    }

    return low - 1;
  }
}

/// Number of the calendar day of [date] where the user is.
int _localDay(DateTime date) {
  final local = date.toLocal();

  return DateTime.utc(
        local.year,
        local.month,
        local.day,
      ).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
}
