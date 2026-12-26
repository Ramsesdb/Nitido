import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/exchange-rate/exchange_rate_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/currency/currency_display_policy_resolver.dart';
import 'package:nitido/core/models/currency/currency_type.enum.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate_table.dart';
import 'package:nitido/core/services/dolar_api_service.dart';
import 'package:nitido/core/services/rate_providers/frankfurter_client.dart';
import 'package:nitido/core/services/rate_providers/rate_source.dart';
import 'package:nitido/core/utils/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What happened with each currency after downloading its rates.
class RateRefreshResult {
  final Set<String> updated;

  /// They could not be downloaded, or not all of their rates. Try it later.
  final Set<String> failed;

  /// No source has a rate for them, so the user has to type it.
  final Set<String> unavailable;

  const RateRefreshResult({
    this.updated = const {},
    this.failed = const {},
    this.unavailable = const {},
  });
}

/// Downloads the current rates of the currencies that the user has:
///
/// - The official and parallel markets of Venezuela (bolivar and euro) from
///   DolarApi.
/// - The rest from Frankfurter.
class RateRefreshService {
  final AppDB db;
  final ExchangeRateService exchangeRateService;

  RateRefreshService._(this.db)
    : exchangeRateService = ExchangeRateService.instance;

  @visibleForTesting
  RateRefreshService.forTesting(this.db)
    : exchangeRateService = ExchangeRateService.forTesting(db);

  static final RateRefreshService instance = RateRefreshService._(
    AppDB.instance,
  );

  static const _lastRefreshKey = 'last_exchange_rates_refresh';
  static const _refreshInterval = Duration(hours: 12);

  Future<RateRefreshResult>? _running;

  /// Currencies without any source, to not ask for them again and again.
  final _unavailable = <String>{};

  /// Downloads the rates if the last ones are old, or if some currency of the
  /// user still does not have any.
  Future<void> refreshIfNeeded() async {
    final preferences = await SharedPreferences.getInstance();
    final lastRefresh = DateTime.tryParse(
      preferences.getString(_lastRefreshKey) ?? '',
    );

    final isRecent =
        lastRefresh != null &&
        DateTime.now().difference(lastRefresh).abs() < _refreshInterval;

    if (isRecent && !await _someCurrencyHasNoRates()) return;

    await refreshNow();
  }

  /// Downloads the rates, no matter when the last time was.
  Future<RateRefreshResult> refreshNow() =>
      _running ??= _refresh().whenComplete(() => _running = null);

  Future<bool> _someCurrencyHasNoRates() async {
    final rates = await exchangeRateService.watchRates().first;

    return (await _getCurrenciesInUse())
        .difference(_unavailable)
        .difference(rates.currencies.toSet())
        .isNotEmpty;
  }

  Future<RateRefreshResult> _refresh() async {
    final updated = <String>{};
    final failed = <String>{};
    final unavailable = <String>{};

    final rates = <AutomaticRate>[];
    final pending = await _getCurrenciesInUse();

    if (pending.remove('VES')) {
      // The dashboard always compares both, so get the euro also when the user
      // does not have any
      pending.add('EUR');

      final [dollar, euro] = await Future.wait([
        DolarApiService.instance.fetchAllRates(),
        DolarApiService.instance.fetchAllEurRates(),
      ]);

      for (final (source, name) in [
        (RateSource.bcv, 'oficial'),
        (RateSource.paralelo, 'paralelo'),
      ]) {
        final bolivarsPerDollar = _findRate(dollar, name);
        final bolivarsPerEuro = _findRate(euro, name);

        if (bolivarsPerDollar == null) {
          failed.add('VES');
          continue;
        }

        rates.add((
          currencyCode: 'VES',
          valueInUsd: 1 / bolivarsPerDollar,
          source: source,
        ));
        updated.add('VES');

        if (bolivarsPerEuro != null) {
          rates.add((
            currencyCode: 'EUR',
            valueInUsd: bolivarsPerEuro / bolivarsPerDollar,
            source: source,
          ));
          updated.add('EUR');
          pending.remove('EUR');
        }
      }
    }

    await Future.wait([
      for (final currency in pending)
        () async {
          try {
            final unitsPerDollar = await FrankfurterClient()
                .fetchUnitsPerDollar(currency);

            if (unitsPerDollar == null) {
              unavailable.add(currency);
              return;
            }

            rates.add((
              currencyCode: currency,
              valueInUsd: 1 / unitsPerDollar,
              source: RateSource.autoFrankfurter,
            ));
            updated.add(currency);
          } catch (e) {
            Logger.printDebug('The rate of $currency is not available: $e');
            failed.add(currency);
          }
        }(),
    ]);

    await exchangeRateService.saveAutomaticRates(rates);
    _unavailable.addAll(unavailable);

    if (failed.isEmpty) {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(
        _lastRefreshKey,
        DateTime.now().toIso8601String(),
      );
    }

    return RateRefreshResult(
      updated: updated,
      failed: failed,
      unavailable: unavailable,
    );
  }

  double? _findRate(List<DolarApiRate> rates, String name) {
    for (final rate in rates) {
      if (rate.fuente == name && rate.promedio > 0) return rate.promedio;
    }

    return null;
  }

  /// Currencies that need a rate: the ones of the accounts and the debts, and
  /// the ones in which the user wants to see the money. Nobody publishes the
  /// rates of the custom ones, and Frankfurter does not have cryptocurrencies.
  Future<Set<String>> _getCurrenciesInUse() async {
    Future<List<String>> read(TableInfo table, GeneratedColumn<String> code) =>
        (db.selectOnly(
          table,
          distinct: true,
        )..addColumns([code])).map((row) => row.read(code)!).get();

    final policy = CurrencyDisplayPolicyResolver.buildPolicy(
      preferredCurrency: appStateSettings[SettingKey.preferredCurrency],
      currencyMode: appStateSettings[SettingKey.currencyMode],
      secondaryCurrency: appStateSettings[SettingKey.secondaryCurrency],
    );

    final codes = {
      ...await read(db.accounts, db.accounts.currencyId),
      ...await read(db.debts, db.debts.currencyId),
      ...policy.displayCurrencies(),
      ?appStateSettings[SettingKey.preferredCurrency],
    };

    final currencies =
        await (db.select(db.currencies)..where(
              (currency) =>
                  currency.code.isIn(codes) &
                  currency.code.equals(ExchangeRateTable.baseCurrency).not() &
                  currency.type.equals(CurrencyType.fiat.dbValue),
            ))
            .get();

    return {for (final currency in currencies) currency.code};
  }
}
