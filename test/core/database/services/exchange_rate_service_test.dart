import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/exchange-rate/exchange_rate_service.dart';
import 'package:nitido/core/services/rate_providers/rate_source.dart';

import '../../../support/app_database.dart';

void main() {
  useAppDatabase();

  final service = ExchangeRateService.instance;
  final june5 = DateTime(2026, 6, 5, 9);

  Future<List<ExchangeRateInDB>> stored() => db.select(db.exchangeRates).get();

  /// "1 [currency] = [value] of the preferred currency"
  Future<void> type(String currency, double value, {DateTime? date}) =>
      service.saveManualRate(
        ExchangeRateInDB(
          id: 'typed $currency $value',
          date: date ?? june5,
          currencyCode: currency,
          exchangeRate: value,
        ),
      );

  Future<double?> convert(
    double amount,
    String from,
    String to, {
    DateTime? date,
  }) => service
      .calculateExchangeRate(
        fromCurrency: from,
        toCurrency: to,
        amount: amount,
        date: date ?? june5,
      )
      .first;

  group('a rate typed by the user', () {
    test('is understood in the preferred currency', () async {
      await type('VES', 1 / 40);
      expect(await convert(100, 'VES', 'USD'), closeTo(2.5, 1e-9));

      await setPreferences(currency: 'VES');
      await type('USD', 50);
      expect(await convert(100, 'VES', 'USD'), closeTo(2, 1e-9));

      await type('EUR', 60);
      expect(await convert(1, 'EUR', 'USD'), closeTo(1.2, 1e-9));
      expect(await convert(1, 'EUR', 'VES'), closeTo(60, 1e-9));
    });

    test('replaces only the one of the same day', () async {
      await type('VES', 1 / 40, date: DateTime(2026, 6, 5, 0, 30));
      // In Venezuela it is already the next day in UTC
      await type('VES', 1 / 41, date: DateTime(2026, 6, 5, 23, 30));
      await type('VES', 1 / 42, date: DateTime(2026, 6, 6, 0, 30));

      final rates = (await stored()).map((rate) => 1 / rate.exchangeRate);

      expect(rates, unorderedEquals([closeTo(41, 1e-9), closeTo(42, 1e-9)]));
    });

    test('does not delete the automatic ones', () async {
      await addRate(40, date: june5);
      await addRate(60, date: june5, source: 'paralelo');
      await type('VES', 1 / 45);

      expect(await stored(), hasLength(3));
      expect(await convert(45, 'VES', 'USD'), closeTo(1, 1e-9));
    });

    test(
      'can not be saved without knowing what the preferred one is worth',
      () async {
        await setPreferences(currency: 'VES');

        await expectLater(
          type('EUR', 60),
          throwsA(
            isA<MissingBaseRateException>().having(
              (e) => e.currencyCode,
              'currency',
              'VES',
            ),
          ),
        );
        expect(await stored(), isEmpty);
      },
    );

    test('is only for other currencies, and has some value', () async {
      await expectLater(type('USD', 1), throwsArgumentError);
      await expectLater(type('VES', 0), throwsArgumentError);
      expect(await stored(), isEmpty);
    });
  });

  test('changing the preferred currency does not touch the rates', () async {
    await addRate(40, date: june5);
    await addRate(1 / 1.2, currency: 'EUR', date: june5);
    final before = await stored();

    Future<Map<String, double>> shown() async => {
      for (final rate in await service.getExchangeRates().first)
        rate.currency.code: double.parse(rate.exchangeRate.toStringAsFixed(6)),
    };

    expect(await shown(), {'EUR': 1.2, 'VES': 0.025});

    await setPreferences(currency: 'VES');
    expect(await shown(), {'EUR': 48, 'USD': 40});

    await setPreferences(currency: 'EUR');
    expect(await shown(), {'USD': 0.833333, 'VES': 0.020833});

    await setPreferences(currency: 'USD');
    expect(await shown(), {'EUR': 1.2, 'VES': 0.025});
    expect(await stored(), before);
  });

  test(
    'saving again the automatic rates of today keeps only the last',
    () async {
      for (final bolivars in [40.0, 41.0]) {
        await service.saveAutomaticRates([
          for (final source in [RateSource.bcv, RateSource.paralelo])
            (currencyCode: 'VES', valueInUsd: 1 / bolivars, source: source),
        ]);
      }

      final rates = await stored();

      expect(
        rates.map((rate) => rate.source),
        unorderedEquals(['bcv', 'paralelo']),
      );
      expect(rates.map((rate) => rate.exchangeRate), everyElement(1 / 41));
    },
  );

  group('the streams', () {
    test('give the new rate as soon as it changes', () async {
      final seen = <double?>[];
      final subscription = service
          .calculateExchangeRate(fromCurrency: 'USD', toCurrency: 'VES')
          .listen((rate) => seen.add(rate?.roundToDouble()));

      Future<void> wait() =>
          Future<void>.delayed(const Duration(milliseconds: 100));

      await wait();
      await addRate(40);
      await wait();
      await addRate(60, source: 'paralelo');
      await setPreferences(source: 'paralelo');
      await wait();
      await subscription.cancel();

      expect(seen.first, isNull);
      expect(seen, containsAllInOrder([null, 40, 60]));
      expect(seen.last, 60);
    });

    test('share the same table between all of the listeners', () async {
      await addRate(40);

      final tables = await Future.wait([
        for (var i = 0; i < 3; i++) service.watchRates().first,
      ]);

      expect(tables.toSet(), hasLength(1));

      await addRate(50, date: DateTime.now().add(const Duration(seconds: 1)));

      expect(await service.watchRates().first, isNot(same(tables.first)));
    });
  });

  test('tells whether there is already a manual rate for a day', () async {
    await addRate(40, date: june5);
    expect(await service.hasManualRate('VES', june5).first, isFalse);

    await type('VES', 1 / 45);
    expect(await service.hasManualRate('VES', june5).first, isTrue);
    expect(
      await service.hasManualRate('VES', DateTime(2026, 6, 6)).first,
      isFalse,
    );

    // The old ones have no source
    await (db.update(
      db.exchangeRates,
    )).write(const ExchangeRatesCompanion(source: Value(null)));
    expect(await service.hasManualRate('VES', june5).first, isTrue);
  });
}
