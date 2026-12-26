import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/models/date-utils/periodicity.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'hidden_mode.dart';

final db = AppDB.instance;

/// Runs the tests of the file with the real database of the app, in a temporary
/// folder. Every test starts without accounts, transactions, debts or rates,
/// and with the dollar as the preferred currency.
void useAppDatabase() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory folder;

  setUpAll(() async {
    folder = await Directory.systemTemp.createTemp('nitido_test_');

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => folder.path,
        );
    SharedPreferences.setMockInitialValues({});

    await db.customSelect('SELECT 1').get();
    await UserSettingService.instance.initializeGlobalStateMap();
    listenVisibleAccounts();
  });

  setUp(() async {
    await db.transaction(() async {
      for (final table in <TableInfo>[
        db.transactionTags,
        db.transactions,
        db.debts,
        db.accounts,
        db.exchangeRates,
      ]) {
        await db.delete(table).go();
      }

      await db
          .into(db.categories)
          .insertOnConflictUpdate(
            const CategoryInDB(
              id: 'category',
              name: 'category',
              iconId: 'wallet',
              color: '4385be',
              type: CategoryType.B,
              displayOrder: 0,
            ),
          );
    });

    await setPreferences(currency: 'USD', source: 'bcv');
  });

  tearDownAll(() async {
    // Drift waits for timers of the fake clock of `testWidgets`, and those will
    // never fire
    await db.close().timeout(const Duration(seconds: 3), onTimeout: () {});
    await folder.delete(recursive: true);
  });
}

Future<void> setPreferences({String? currency, String? source}) async {
  final settings = UserSettingService.instance;

  if (currency != null) {
    await settings.setItem(SettingKey.preferredCurrency, currency);
  }
  if (source != null) {
    await settings.setItem(SettingKey.preferredRateSource, source);
  }
}

Future<void> addAccount(
  String id, {
  String currency = 'USD',
  double iniValue = 0,
  DateTime? date,
  DateTime? trackedSince,
  AccountType type = AccountType.normal,
}) => db
    .into(db.accounts)
    .insert(
      AccountInDB(
        id: id,
        name: id,
        iniValue: iniValue,
        date: date ?? DateTime(2020),
        type: type,
        iconId: 'wallet',
        displayOrder: 0,
        currencyId: currency,
        trackedSince: trackedSince,
      ),
    );

/// Saves the rate of one US dollar: `unitsPerDollar` of [currency].
Future<void> addRate(
  double unitsPerDollar, {
  String currency = 'VES',
  DateTime? date,
  String? source = 'bcv',
}) async {
  final day = date ?? DateTime.now();

  await db
      .into(db.exchangeRates)
      .insert(
        ExchangeRateInDB(
          id: '$currency-$source-${day.toIso8601String()}',
          date: day,
          currencyCode: currency,
          exchangeRate: 1 / unitsPerDollar,
          source: source,
        ),
      );
}

/// Adds an income, an expense when [value] is negative, or a transfer when
/// there is an account to receive it.
Future<TransactionInDB> addTransaction(
  String id,
  double value, {
  required String account,
  String? to,
  double? valueInDestiny,
  DateTime? date,
  TransactionStatus? status = TransactionStatus.reconciled,
  double? rateApplied,
  String? rateSource,
  String? rateCurrency,
  String? debtId,
  Periodicity? repeatEach,
  DateTime? endDate,
  int? remainingTransactions,
}) async {
  final transaction = TransactionInDB(
    id: id,
    date: date ?? DateTime.now().subtract(const Duration(minutes: 5)),
    accountID: account,
    receivingAccountID: to,
    categoryID: to == null ? 'category' : null,
    value: value,
    valueInDestiny: valueInDestiny,
    type: to != null
        ? TransactionType.transfer
        : value < 0
        ? TransactionType.expense
        : TransactionType.income,
    status: status,
    isHidden: false,
    createdAt: DateTime(2024),
    exchangeRateApplied: rateApplied,
    exchangeRateSource: rateSource,
    exchangeRateCurrency: rateCurrency,
    debtId: debtId,
    intervalPeriod: repeatEach,
    intervalEach: repeatEach == null ? null : 1,
    endDate: endDate,
    remainingTransactions: remainingTransactions,
  );

  await db.into(db.transactions).insert(transaction);

  return transaction;
}
