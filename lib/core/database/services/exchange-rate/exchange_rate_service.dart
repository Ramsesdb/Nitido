import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate_table.dart';
import 'package:nitido/core/services/rate_providers/rate_source.dart';
import 'package:nitido/core/utils/uuid.dart';
import 'package:rxdart/rxdart.dart';

import '../../app_db.dart';
import '../user-setting/user_setting_service.dart';

/// The rate can not be saved, because the app does not know yet how many units
/// of [currencyCode] (the preferred currency) one US dollar is worth.
class MissingBaseRateException implements Exception {
  final String currencyCode;

  const MissingBaseRateException(this.currencyCode);

  @override
  String toString() =>
      'Add first the exchange rate of USD, to know how many $currencyCode it '
      'is worth';
}

/// A rate that comes from the internet: one unit of [currencyCode] is worth
/// [valueInUsd] US dollars.
typedef AutomaticRate = ({
  String currencyCode,
  double valueInUsd,
  RateSource source,
});

/// Reads and saves the exchange rates.
///
/// They are stored against the US dollar (see [ExchangeRateTable]), but the
/// rates that this service gives and takes to show them to the user are always
/// against the preferred currency: "1 `currencyCode` = X preferred".
class ExchangeRateService {
  final AppDB db;

  ExchangeRateService._(this.db);

  ExchangeRateService.forTesting(this.db);

  static final ExchangeRateService instance = ExchangeRateService._(
    AppDB.instance,
  );

  String get _preferredCurrency =>
      appStateSettings[SettingKey.preferredCurrency] ??
      ExchangeRateTable.baseCurrency;

  String? get _preferredSource =>
      appStateSettings[SettingKey.preferredRateSource];

  Object? _tableVersion;
  Future<ExchangeRateTable>? _table;

  /// Every rate of the user. Emits again when the rates change, and also when
  /// the user chooses another preferred currency or rate source.
  Stream<ExchangeRateTable> watchRates() {
    final preferences =
        (db.select(db.userSettings)
              ..where(
                (s) => s.settingKey.isInValues([
                  SettingKey.preferredCurrency,
                  SettingKey.preferredRateSource,
                ]),
              )
              ..orderBy([(s) => OrderingTerm.asc(s.settingKey)]))
            .watch()
            .map((settings) => settings.map((s) => s.settingValue).join('|'))
            .distinct();

    return Rx.combineLatest2(_watchTable(), preferences, (rates, _) => rates);
  }

  /// The rates are only read and sorted once per change, no matter how many
  /// widgets are using them.
  ///
  /// Drift repeats the query below on every change, and gives the same row to
  /// all the listeners. So another row means that there are other rates.
  Stream<ExchangeRateTable> _watchTable() {
    return db
        .customSelect('SELECT 1', readsFrom: {db.exchangeRates})
        .watch()
        .asyncMap((rows) {
          final version = rows.single.data;

          if (_table == null || !identical(version, _tableVersion)) {
            _tableVersion = version;
            _table = db
                .select(db.exchangeRates)
                .get()
                .then(ExchangeRateTable.new);
          }

          return _table!;
        });
  }

  /// Convert [amount] from [fromCurrency] to [toCurrency], with the rates that
  /// were in force on [date] (today by default). See
  /// [ExchangeRateTable.rateInForce] to know which ones they are.
  ///
  /// [source] is the market to use when the bolivar is involved. By default,
  /// the one that the user prefers.
  ///
  /// Emits `null` when some rate is unknown. Do not show that amount as if the
  /// currencies had the same value: tell the user, or leave it out.
  Stream<double?> calculateExchangeRate({
    required String fromCurrency,
    required String toCurrency,
    num amount = 1,
    DateTime? date,
    String? source,
    bool oldestRateIfMissing = false,
  }) {
    if (fromCurrency == toCurrency) return Stream.value(amount.toDouble());

    return watchRates().map(
      (rates) => rates.convert(
        amount,
        from: fromCurrency,
        to: toCurrency,
        date: date,
        source: source ?? _preferredSource,
        oldestIfMissing: oldestRateIfMissing,
      ),
    );
  }

  /// Same as [calculateExchangeRate], to the preferred currency of the user.
  Stream<double?> calculateExchangeRateToPreferredCurrency({
    required String fromCurrency,
    num amount = 1,
    DateTime? date,
  }) => watchRates().map(
    (rates) => rates.convert(
      amount,
      from: fromCurrency,
      to: _preferredCurrency,
      date: date,
      source: _preferredSource,
    ),
  );

  /// The newest rates of every currency, one for each source that has a rate
  /// of the last day.
  Stream<List<ExchangeRate>> getExchangeRates() => _watchAgainstPreferred(
    (rates) => [
      for (final currency in {
        ...rates.currencies,
        ExchangeRateTable.baseCurrency,
      }.toList()..sort())
        ...rates.latestRatesOf(
          currency,
          target: _preferredCurrency,
          source: _preferredSource,
        ),
    ],
  );

  /// All the rates that a currency has had, the newest first.
  Stream<List<ExchangeRate>> getExchangeRatesOf(String currencyCode) =>
      _watchAgainstPreferred(
        (rates) => rates.ratesOf(
          currencyCode,
          target: _preferredCurrency,
          source: _preferredSource,
        ),
      );

  /// Whether the user has already typed a rate for that currency and day.
  Stream<bool> hasManualRate(String currencyCode, DateTime date) =>
      getExchangeRatesOf(currencyCode).map(
        (rates) => rates.any(
          (rate) =>
              RateSource.fromDb(rate.source) == RateSource.manual &&
              DateUtils.isSameDay(rate.date, date),
        ),
      );

  Stream<List<ExchangeRate>> _watchAgainstPreferred(
    List<ExchangeRateInDB> Function(ExchangeRateTable rates) select,
  ) {
    return Rx.combineLatest2(watchRates(), db.select(db.currencies).watch(), (
      rates,
      currencies,
    ) {
      final currencyByCode = {
        for (final currency in currencies)
          currency.code.toUpperCase(): currency,
      };

      return [
        for (final rate in select(rates))
          if (currencyByCode[rate.currencyCode] case final currency?)
            ExchangeRate(
              id: rate.id,
              date: rate.date,
              currency: currency,
              exchangeRate: rate.exchangeRate,
              source: rate.source,
            ),
      ];
    });
  }

  /// Save a rate typed by the user: "1 `currencyCode` = X preferred".
  ///
  /// There is only one for each currency and day, and it goes before the
  /// automatic rates of that day. The next day, the automatic ones are used
  /// again.
  ///
  /// Throws a [MissingBaseRateException] if the preferred currency is not the
  /// US dollar and the rate between both is unknown.
  Future<void> saveManualRate(ExchangeRateInDB rate) async {
    final preferredCurrency = _preferredCurrency;

    if (rate.currencyCode == preferredCurrency || rate.exchangeRate <= 0) {
      throw ArgumentError.value(rate, 'rate');
    }

    final ExchangeRateInDB toStore;

    if (rate.currencyCode == ExchangeRateTable.baseCurrency) {
      toStore = rate.copyWith(
        currencyCode: preferredCurrency,
        exchangeRate: 1 / rate.exchangeRate,
      );
    } else {
      final valueInBase = (await watchRates().first).convert(
        rate.exchangeRate,
        from: preferredCurrency,
        to: ExchangeRateTable.baseCurrency,
        date: rate.date,
        source: _preferredSource,
        oldestIfMissing: true,
      );

      if (valueInBase == null) {
        throw MissingBaseRateException(preferredCurrency);
      }

      toStore = rate.copyWith(exchangeRate: valueInBase);
    }

    await _save(toStore.copyWith(source: Value(RateSource.manual.dbValue)));
  }

  /// Save the rates of today that come from the internet.
  Future<void> saveAutomaticRates(Iterable<AutomaticRate> rates) {
    final now = DateTime.now();

    return db.transaction(() async {
      for (final rate in rates) {
        await _save(
          ExchangeRateInDB(
            id: generateUUID(),
            date: now,
            currencyCode: rate.currencyCode,
            exchangeRate: rate.valueInUsd,
            source: rate.source.dbValue,
          ),
        );
      }
    });
  }

  /// Saves the rate instead of the one of the same currency, source and day.
  Future<void> _save(ExchangeRateInDB rate) => db.transaction(() async {
    final day = rate.date.toLocal();

    final sameDay =
        await (db.select(db.exchangeRates)..where(
              (e) =>
                  e.currencyCode.equals(rate.currencyCode) &
                  e.date.isBiggerOrEqualValue(DateUtils.dateOnly(day)) &
                  e.date.isSmallerThanValue(
                    DateTime(day.year, day.month, day.day + 1),
                  ),
            ))
            .get();

    final replacedIds = [
      for (final other in sameDay)
        if (RateSource.fromDb(other.source) == RateSource.fromDb(rate.source))
          other.id,
    ];

    await (db.delete(
      db.exchangeRates,
    )..where((e) => e.id.isIn([rate.id, ...replacedIds]))).go();

    await db
        .into(db.exchangeRates)
        .insert(rate.copyWith(id: replacedIds.firstOrNull));
  });

  Future<int> deleteExchangeRateById(String id) {
    return (db.delete(db.exchangeRates)..where((e) => e.id.equals(id))).go();
  }
}
