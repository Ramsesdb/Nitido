import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate_table.dart';
import 'package:nitido/core/services/rate_providers/rate_source.dart';

void main() {
  /// "1 [currency] = [value] USD"
  ExchangeRateInDB rate(
    String currency,
    double value, {
    required DateTime date,
    String? source = 'bcv',
  }) => ExchangeRateInDB(
    id: '$currency $source $date',
    date: date,
    currencyCode: currency,
    exchangeRate: value,
    source: source,
  );

  final june1 = DateTime(2026, 6, 1, 9);
  final june5 = DateTime(2026, 6, 5, 9);
  final june10 = DateTime(2026, 6, 10, 9);
  final june20 = DateTime(2026, 6, 20, 9);

  test('a rate in another currency counts once that one has a rate', () {
    final pending = [
      rate(
        'EUR',
        600,
        date: june1,
      ).copyWith(exchangeRateCurrency: const Value('VES')),
    ];

    expect(ExchangeRateTable(pending).rateInForce('EUR', date: june1), isNull);

    final table = ExchangeRateTable([
      ...pending,
      rate('VES', 1 / 500, date: june5),
    ]);
    // The oldest one, as there was none that day
    expect(
      table.convert(10, from: 'EUR', to: 'USD', date: june20),
      closeTo(12, 1e-9),
    );

    // With the bolivars of its own market
    final parallel = ExchangeRateTable([
      rate(
        'EUR',
        720,
        date: june1,
        source: 'paralelo',
      ).copyWith(exchangeRateCurrency: const Value('VES')),
      rate('VES', 1 / 500, date: june1),
      rate('VES', 1 / 600, date: june1, source: 'paralelo'),
    ]);
    expect(
      parallel.rateInForce('EUR', date: june1)!.exchangeRate,
      closeTo(1.2, 1e-9),
    );
  });

  group('convert', () {
    final rates = ExchangeRateTable([
      rate('VES', 1 / 40, date: june1),
      rate('VES', 1 / 50, date: june10),
      rate('EUR', 1.2, date: june1),
    ]);

    test('works between any currencies, in both directions', () {
      for (final (amount, from, to, expected) in [
        (100, 'VES', 'USD', 2),
        (2, 'USD', 'VES', 100),
        (10, 'EUR', 'USD', 12),
        (10, 'EUR', 'VES', 600),
        (600, 'VES', 'EUR', 10),
        (7, 'VES', 'VES', 7),
      ]) {
        expect(
          rates.convert(amount, from: from, to: to, date: june20),
          closeTo(expected, 1e-9),
          reason: '$amount $from to $to',
        );
      }
    });

    test('uses the rate of the day, and not one of the future', () {
      double? on(DateTime date) =>
          rates.convert(100, from: 'VES', to: 'USD', date: date);

      expect(on(june1), closeTo(2.5, 1e-9));
      expect(on(june5), closeTo(2.5, 1e-9));
      // Anytime of the day, also before the rate was downloaded
      expect(on(DateTime(2026, 6, 10)), closeTo(2, 1e-9));
      expect(on(DateTime(2026, 6, 10, 23, 59)), closeTo(2, 1e-9));
      expect(on(DateTime(2026, 5, 31, 23, 59)), isNull);
    });

    test('takes the oldest rate for the days before it, only if asked', () {
      expect(
        rates.convert(
          100,
          from: 'VES',
          to: 'USD',
          date: DateTime(2020),
          oldestIfMissing: true,
        ),
        closeTo(2.5, 1e-9),
      );
    });

    test('an unknown rate is never 1', () {
      expect(rates.convert(100, from: 'GBP', to: 'USD', date: june20), isNull);
      expect(rates.convert(100, from: 'VES', to: 'GBP', date: june20), isNull);

      final total = rates.convertAll(
        {'USD': 5, 'VES': 100, 'GBP': 3, 'JPY': 0},
        to: 'USD',
        date: june20,
      );

      expect(total.total, closeTo(7, 1e-9));
      expect(total.missingCurrencies, {'GBP'});
    });
  });

  group('rateInForce', () {
    double? value(
      List<ExchangeRateInDB> rates, {
      required DateTime date,
      String? source,
    }) => ExchangeRateTable(
      rates,
    ).rateInForce('VES', date: date, source: source)?.exchangeRate;

    test('uses the market that the user prefers, or the official one', () {
      final rates = [
        rate('VES', 1 / 40, date: june1),
        rate('VES', 1 / 60, date: june1, source: 'paralelo'),
      ];

      expect(value(rates, date: june5), 1 / 40);
      expect(value(rates, date: june5, source: 'bcv'), 1 / 40);
      expect(value(rates, date: june5, source: 'paralelo'), 1 / 60);
    });

    test(
      'an old rate of the preferred market beats a new one of the other',
      () {
        final rates = [
          rate('VES', 1 / 40, date: june1),
          rate('VES', 1 / 60, date: june10, source: 'paralelo'),
        ];

        expect(value(rates, date: june20), 1 / 40);
        expect(value(rates, date: june20, source: 'paralelo'), 1 / 60);
      },
    );

    test('takes the other market when there is nothing else', () {
      final rates = [rate('VES', 1 / 60, date: june1, source: 'paralelo')];

      expect(value(rates, date: june5, source: 'bcv'), 1 / 60);
    });

    test('the rate that the user typed wins on its day, but not later', () {
      final rates = [
        rate('VES', 1 / 40, date: june1),
        rate('VES', 1 / 45, date: june5, source: 'manual'),
        rate('VES', 1 / 41, date: june5),
        rate('VES', 1 / 50, date: june10),
      ];

      expect(value(rates, date: june5), 1 / 45);
      expect(value(rates, date: DateTime(2026, 6, 8)), 1 / 45);
      expect(value(rates, date: june10), 1 / 50);
    });

    test('an old rate without source is one typed by the user', () {
      final rates = [
        rate('VES', 1 / 40, date: june1),
        rate('VES', 1 / 45, date: june1, source: null),
      ];

      expect(value(rates, date: june1), 1 / 45);
    });

    test('ignores the rates that are not valid', () {
      expect(
        value([
          rate('VES', 1 / 40, date: june1),
          rate('VES', 0, date: june5),
        ], date: june10),
        1 / 40,
      );
    });
  });

  group('ratesBetween', () {
    final rates = ExchangeRateTable([
      rate('VES', 1 / 40, date: june1),
      rate('VES', 1 / 60, date: june1, source: 'paralelo'),
      rate('EUR', 1.2, date: june1, source: 'auto_frankfurter'),
      rate('COP', 1 / 4000, date: june1, source: 'auto_frankfurter'),
    ]);

    test('starts with the one that the app uses', () {
      final dollar = rates.ratesBetween(
        'USD',
        'VES',
        date: june5,
        source: 'paralelo',
      );

      expect(dollar.keys, [RateSource.paralelo, RateSource.bcv]);
      expect(dollar[RateSource.paralelo], closeTo(60, 1e-9));
      expect(dollar[RateSource.bcv], closeTo(40, 1e-9));

      final euro = rates.ratesBetween('EUR', 'VES', date: june5);

      expect(euro.keys, [RateSource.bcv, RateSource.paralelo]);
      expect(euro[RateSource.bcv], closeTo(48, 1e-9));
      expect(euro[RateSource.paralelo], closeTo(72, 1e-9));
    });

    test('there are no markets without bolivars', () {
      final result = rates.ratesBetween('EUR', 'COP', date: june5);

      expect(result.keys, [RateSource.autoFrankfurter]);
      expect(result.values.single, closeTo(4800, 1e-6));
    });

    test('is empty when there is nothing to convert or no rate', () {
      expect(rates.ratesBetween('USD', 'USD', date: june5), isEmpty);
      expect(rates.ratesBetween('USD', 'GBP', date: june5), isEmpty);
    });

    test('a manual rate goes first, and the markets come after', () {
      final result = ExchangeRateTable([
        rate('VES', 1 / 40, date: june1),
        rate('VES', 1 / 45, date: june1, source: 'manual'),
      ]).ratesBetween('USD', 'VES', date: june5);

      expect(result.keys, [RateSource.manual, RateSource.bcv]);
      expect(result[RateSource.manual], closeTo(45, 1e-9));
      expect(result[RateSource.bcv], closeTo(40, 1e-9));
    });
  });

  group('marketRate', () {
    test('does not mix the markets', () {
      final rates = ExchangeRateTable([rate('VES', 1 / 40, date: june1)]);

      double? of(RateSource market) =>
          rates.marketRate(market, from: 'USD', to: 'VES', date: june5);

      expect(of(RateSource.bcv), closeTo(40, 1e-9));
      expect(of(RateSource.paralelo), isNull);
    });
  });

  group('ratesOf', () {
    test('gives the history of a currency in other one, newest first', () {
      final rates = ExchangeRateTable([
        rate('VES', 1 / 40, date: june1),
        rate('VES', 1 / 50, date: june10),
        rate('EUR', 1.2, date: june1),
        rate('EUR', 1.1, date: june10),
      ]);

      List<double> of(String currency, String target) => [
        for (final rate in rates.ratesOf(currency, target: target))
          double.parse(rate.exchangeRate.toStringAsFixed(6)),
      ];

      expect(of('VES', 'USD'), [0.02, 0.025]);
      expect(of('USD', 'VES'), [50, 40]);
      expect(of('EUR', 'VES'), [55, 48]);
      expect(of('USD', 'USD'), isEmpty);
    });
  });
}
