import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/currency/currency.dart';
import 'package:nitido/core/utils/logger.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// What the user would lose if a currency was deleted.
class CurrencyUsage {
  const CurrencyUsage({
    required this.accounts,
    required this.debts,
    required this.isDisplayCurrency,
  });

  final List<AccountInDB> accounts;
  final List<DebtInDB> debts;

  /// Whether the app displays the totals in this currency
  final bool isDisplayCurrency;

  bool get isInUse =>
      isDisplayCurrency || accounts.isNotEmpty || debts.isNotEmpty;
}

class CurrencyService {
  final AppDB db;

  CurrencyService._(this.db);
  static final CurrencyService instance = CurrencyService._(AppDB.instance);

  Future<int> insertCurrency(CurrencyInDB currency) {
    return db.into(db.currencies).insert(currency);
  }

  Future<CurrencyUsage> getCurrencyUsage(String currencyCode) async =>
      CurrencyUsage(
        accounts: await (db.select(
          db.accounts,
        )..where((account) => account.currencyId.equals(currencyCode))).get(),
        debts: await (db.select(
          db.debts,
        )..where((debt) => debt.currencyId.equals(currencyCode))).get(),
        isDisplayCurrency: [
          SettingKey.preferredCurrency,
          SettingKey.secondaryCurrency,
        ].any((key) => appStateSettings[key] == currencyCode),
      );

  /// Deletes a currency that nothing uses. Throws a [StateError] otherwise: the
  /// database would also delete its accounts and debts.
  Future<int> deleteCurrency(String currencyCode) => db.transaction(() async {
    if ((await getCurrencyUsage(currencyCode)).isInUse) {
      throw StateError('The currency $currencyCode is in use');
    }

    return (db.delete(
      db.currencies,
    )..where((tbl) => tbl.code.equals(currencyCode))).go();
  });

  Future<int> updateCurrency(String currencyCode, CurrencyInDB currency) {
    return (db.update(
      db.currencies,
    )..where((tbl) => tbl.code.equals(currencyCode))).write(currency);
  }

  /// Get all the currencies available in the app, regardless if the user is using them or not.
  /// This include the default currencies that come with the app and the ones added by the user.
  Stream<List<Currency>?> getAllCurrencies() {
    return db
        .select(db.currencies)
        .map((e) => Currency.fromDB(currencyInDB: e))
        .watch();
  }

  /// Get a currency by its code
  Stream<Currency?> getCurrencyByCode(String code) {
    return (db.select(db.currencies)..where((a) => a.code.equals(code)))
        .map((e) => Currency.fromDB(currencyInDB: e))
        .watchSingleOrNull();
  }

  Stream<List<Currency>?> searchCurrencies(String? toSearch) {
    if (toSearch == null || toSearch.trim() == '') return getAllCurrencies();

    toSearch = '%${toSearch.trim()}%';

    return (db.select(db.currencies)
          ..where((a) => a.code.like(toSearch!) | a.name.like(toSearch)))
        .map((e) => Currency.fromDB(currencyInDB: e))
        .watch();
  }

  /// Get the preferred currency of the user. If not set, get the device
  /// default currency.
  ///
  /// If you want to just get the code of the preferred currency, use
  /// `appStateSettings[SettingKey.preferredCurrency]` instead.
  ///
  /// **Auto-heal**: if the stored value is `'DUAL'` (a UI-only label
  /// accidentally persisted by a previous onboarding bug), it is silently
  /// corrected to `'USD'` so the currency manager works again.
  Stream<Currency> ensureAndGetPreferredCurrency({
    bool listenToChanges = true,
  }) {
    var currencyCode = appStateSettings[SettingKey.preferredCurrency];

    // ── Auto-heal legacy 'DUAL' value ──────────────────────────────
    if (currencyCode == 'DUAL') {
      currencyCode = 'USD';
      // Fire-and-forget: fix the persisted value so this only runs once.
      UserSettingService.instance.setItem(
        SettingKey.preferredCurrency,
        currencyCode,
      );
    }

    if (!listenToChanges && currencyCode != null) {
      return getCurrencyByCode(currencyCode).map((currency) => currency!);
    }

    final settingService = UserSettingService.instance;

    return settingService
        .getSettingFromDB(SettingKey.preferredCurrency)
        .asyncMap((currencyCode) async {
          // Also heal inside the stream path (first emission).
          if (currencyCode == null || currencyCode == 'DUAL') {
            currencyCode = currencyCode == 'DUAL'
                ? 'USD'
                : await getDeviceDefaultCurrencyCode();

            await settingService.setItem(
              SettingKey.preferredCurrency,
              currencyCode,
            );
          }

          return (await getCurrencyByCode(currencyCode).first)!;
        });
  }

  /// Load the initial default app currencies from the seeder json file
  Future<dynamic> _getInitialCurrencies() async {
    String defaultCurrencies = await rootBundle.loadString(
      'assets/sql/initial_currencies.json',
    );

    return jsonDecode(defaultCurrencies);
  }

  Future<String> getDeviceDefaultCurrencyCode() async {
    const defaultCurrencyCode = 'USD';

    try {
      String? currentCountryCode =
          WidgetsBinding.instance.platformDispatcher.locale.countryCode;

      if (currentCountryCode == null) {
        return defaultCurrencyCode;
      }

      dynamic json = await _getInitialCurrencies();

      for (final currency in json) {
        if (currency['countryCodes'] != null &&
            (currency['countryCodes'] as List).contains(currentCountryCode)) {
          return currency['code'] as String;
        }
      }
    } catch (e) {
      Logger.printDebug('Error getting default currency: $e');
    }

    return defaultCurrencyCode;
  }

  /// Get the `assets/sql/initial_currencies.json` file and seed the user currencies with its info, based
  /// on the current language of the device.
  ///
  /// This function is called only when the user database is created.
  Future<void> initializeCurrencies() async {
    dynamic json = await _getInitialCurrencies();

    // The category initialization is done before the app language is set, so we need to trigger this:
    String systemLang = AppLocaleUtils.findDeviceLocale().languageCode;

    if (!AppLocaleUtils.supportedLocalesRaw.any((lang) => lang == systemLang)) {
      systemLang = 'en';
    }

    for (final currency in json) {
      final currencyToPush = CurrencyInDB(
        name: currency['names'][systemLang] ?? currency['names']['en'],
        symbol: currency['symbol'],
        code: currency['code'],
        decimalPlaces: currency['decimalPlaces'] ?? 2,
        isDefault: true,
        type: currency['type'] ?? 0,
      );

      await db.into(db.currencies).insert(currencyToPush);
    }
  }
}
