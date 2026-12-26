import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nitido/core/database/services/exchange-rate/exchange_rate_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/services/rate_providers/rate_refresh_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/app_database.dart';

void main() {
  useAppDatabase();

  late RateRefreshService service;

  /// Paths asked to the internet, to know what has been downloaded
  late List<String> requests;

  /// Bolivars of each market, or `null` when that page does not work
  ({num official, num parallel})? dollar, euro;

  /// How many units of each currency a dollar buys. The rest are not found.
  late Map<String, num> frankfurter;
  late bool frankfurterWorks;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    service = RateRefreshService.forTesting(db);
    requests = [];
    dollar = (official: 500, parallel: 600);
    euro = (official: 550, parallel: 690);
    frankfurter = {'EUR': 0.8, 'COP': 4000};
    frankfurterWorks = true;

    appStateSettings[SettingKey.currencyMode] = 'single_usd';
    appStateSettings[SettingKey.secondaryCurrency] = null;
  });

  Future<T> online<T>(Future<T> Function() action) => http.runWithClient(
    action,
    () => MockClient((request) async {
      final path = request.url.path;
      requests.add(path);

      http.Response dolarApi(({num official, num parallel})? rates) =>
          rates == null
          ? http.Response('', 500)
          : http.Response(
              '[{"fuente":"oficial","nombre":"Oficial",'
              '"promedio":${rates.official},'
              '"fechaActualizacion":"2026-12-26T00:00:00Z"},'
              '{"fuente":"paralelo","nombre":"Paralelo",'
              '"promedio":${rates.parallel},'
              '"fechaActualizacion":"2026-12-26T00:00:00Z"}]',
              200,
            );

      if (path.endsWith('/dolares')) return dolarApi(dollar);
      if (path.endsWith('/euros')) return dolarApi(euro);

      if (!frankfurterWorks) throw http.ClientException('No connection');

      final rate = frankfurter[path.split('/').last.toUpperCase()];
      return rate == null
          ? http.Response('{"message":"not found"}', 404)
          : http.Response('{"base":"USD","rate":$rate}', 200);
    }),
  );

  /// What a dollar is worth for the app, by currency and source
  Future<Map<String, double>> stored() async => {
    for (final rate in await db.select(db.exchangeRates).get())
      '${rate.currencyCode} ${rate.source}': double.parse(
        (1 / rate.exchangeRate).toStringAsFixed(6),
      ),
  };

  test(
    'with bolivars, gets both markets for the dollar and the euro',
    () async {
      await addAccount('ves', currency: 'VES');

      final result = await online(service.refreshNow);

      expect(result.updated, {'VES', 'EUR'});
      expect(result.failed, isEmpty);
      expect(await stored(), {
        'VES bcv': 500,
        'VES paralelo': 600,
        'EUR bcv': double.parse((500 / 550).toStringAsFixed(6)),
        'EUR paralelo': double.parse((600 / 690).toStringAsFixed(6)),
      });

      final rates = await ExchangeRateService.instance.watchRates().first;
      expect(rates.convert(1, from: 'EUR', to: 'VES'), closeTo(550, 1e-6));
      expect(
        rates.convert(1, from: 'EUR', to: 'VES', source: 'paralelo'),
        closeTo(690, 1e-6),
      );
    },
  );

  test('without bolivars, does not ask for their rate', () async {
    await addAccount('eur', currency: 'EUR');

    final result = await online(service.refreshNow);

    expect(result.updated, {'EUR'});
    expect(await stored(), {'EUR auto_frankfurter': 0.8});
    expect(requests, hasLength(1));
  });

  test(
    'gets the euro from other source when that of Venezuela fails',
    () async {
      await addAccount('ves', currency: 'VES');
      euro = null;

      final result = await online(service.refreshNow);

      expect(result.updated, {'VES', 'EUR'});
      expect(await stored(), {
        'VES bcv': 500,
        'VES paralelo': 600,
        'EUR auto_frankfurter': 0.8,
      });
    },
  );

  test('does not invent the euro when the dollar fails', () async {
    await addAccount('ves', currency: 'VES');
    dollar = null;

    final result = await online(service.refreshNow);

    expect(result.failed, {'VES'});
    expect(await stored(), {'EUR auto_frankfurter': 0.8});
  });

  test('a currency that no source has is not an error', () async {
    await addAccount('gbp', currency: 'GBP');
    await addAccount('cop', currency: 'COP');

    final result = await online(service.refreshNow);

    expect(result.updated, {'COP'});
    expect(result.unavailable, {'GBP'});
    expect(result.failed, isEmpty);
    expect(await stored(), {'COP auto_frankfurter': 4000});
  });

  group('refreshIfNeeded', () {
    test('does not repeat it until some hours later', () async {
      await addAccount('ves', currency: 'VES');

      await online(service.refreshIfNeeded);
      final first = requests.length;
      expect(first, greaterThan(0));

      await online(service.refreshIfNeeded);
      expect(requests, hasLength(first));
    });

    test('tries it again when some rate failed', () async {
      await addAccount('cop', currency: 'COP');
      frankfurterWorks = false;
      await online(service.refreshIfNeeded);
      expect(await stored(), isEmpty);

      frankfurterWorks = true;
      await online(service.refreshIfNeeded);
      expect(await stored(), {'COP auto_frankfurter': 4000});
    });

    test('gets at once the rate of a new currency', () async {
      await addAccount('eur', currency: 'EUR');
      await online(service.refreshIfNeeded);

      await addAccount('cop', currency: 'COP');
      await online(service.refreshIfNeeded);

      expect(await stored(), {
        'EUR auto_frankfurter': 0.8,
        'COP auto_frankfurter': 4000,
      });
    });

    test('does not ask forever for a currency without rates', () async {
      await addAccount('gbp', currency: 'GBP');

      await online(service.refreshIfNeeded);
      await online(service.refreshIfNeeded);

      expect(requests, hasLength(1));
    });
  });

  test('two calls at the same time only download it once', () async {
    await addAccount('eur', currency: 'EUR');

    await online(
      () => Future.wait([service.refreshNow(), service.refreshNow()]),
    );

    expect(requests, hasLength(1));
  });
}
