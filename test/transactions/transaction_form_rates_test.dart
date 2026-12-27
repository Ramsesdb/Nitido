import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/transactions/form/dialogs/amount_selector.dart';
import 'package:nitido/app/transactions/form/transaction_form.page.dart';
import 'package:nitido/app/transactions/form/widgets/exchange_rate_selector.dart';
import 'package:nitido/app/transactions/form/widgets/transaction_account_selector_row.dart';
import 'package:nitido/app/transactions/form/widgets/transaction_amount_display.dart';
import 'package:nitido/app/transactions/form/widgets/transaction_form_fields.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/debt/debt_direction.enum.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/services/rate_providers/rate_source.dart';
import 'package:nitido/core/utils/unique_app_widgets_keys.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../support/app_database.dart';

void main() {
  useAppDatabase();

  setUp(() async {
    await LocaleSettings.setLocale(AppLocale.en);
    appStateSettings[SettingKey.font] = '0';
    appStateSettings[SettingKey.accentColor] = 'auto';
    appStateSettings[SettingKey.amoledMode] = '0';
    appStateSettings[SettingKey.themeMode] = 'system';

    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    await addRate(500, date: yesterday);
    await addRate(600, date: yesterday, source: 'paralelo');
    await addRate(1 / 1.2, currency: 'EUR', date: yesterday);
  });

  /// The database works in real time, and the animations in the fake one
  Future<void> settle(WidgetTester tester, [int times = 12]) async {
    for (var i = 0; i < times; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<T> real<T>(WidgetTester tester, Future<T> Function() action) async =>
      (await tester.runAsync(action)) as T;

  Future<void> open(
    WidgetTester tester, {
    String? from,
    TransactionType? mode = TransactionType.transfer,
    String? edit,
  }) async {
    await tester.binding.setSurfaceSize(const Size(1400, 1800));
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      TranslationProvider(
        child: Builder(
          builder: (context) => MaterialApp(
            navigatorKey: navigatorKey,
            scaffoldMessengerKey: snackbarKey,
            theme: getThemeData(
              context,
              isDark: false,
              amoledMode: false,
              lightDynamic: null,
              darkDynamic: null,
              accentColor: 'auto',
            ),
            locale: TranslationProvider.of(context).flutterLocale,
            supportedLocales: AppLocaleUtils.supportedLocales,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: const Scaffold(body: SizedBox()),
          ),
        ),
      ),
    );

    final account = from == null
        ? null
        : await real(
            tester,
            () => AccountService.instance.getAccountById(from).first,
          );
    final transaction = edit == null
        ? null
        : await real(
            tester,
            () => TransactionService.instance.getTransactionById(edit).first,
          );

    unawaited(
      navigatorKey.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => TransactionFormPage(
            mode: transaction == null ? mode : null,
            fromAccount: account,
            transactionToEdit: transaction,
          ),
        ),
      ),
    );
    await settle(tester);
  }

  Future<void> chooseDestiny(WidgetTester tester, String id) async {
    TransactionAccountSelectorRow row() =>
        tester.widget(find.byType(TransactionAccountSelectorRow));

    if (row().transferAccount?.id == id) return;

    row().onTransferAccountTap();
    await settle(tester);
    await tester.tap(find.text(id).last);
    await settle(tester);

    final save = find.text(t.ui_actions.save);
    if (save.evaluate().isNotEmpty) {
      await tester.tap(save.last);
      await settle(tester);
    }

    expect(row().transferAccount?.id, id);
  }

  Future<void> writeAmount(WidgetTester tester, double amount) async {
    if (find.byType(AmountSelector).evaluate().isEmpty) {
      await tester.tap(find.byType(TransactionAmountDisplay));
      await settle(tester);
    }

    tester.widget<AmountSelector>(find.byType(AmountSelector)).onSubmit!(
      amount,
    );
    await settle(tester);
  }

  Future<List<TransactionInDB>> save(WidgetTester tester) async {
    await tester.tap(
      find.byKey(const ValueKey('transaction_form_save_button')),
    );
    await settle(tester, 20);

    // Closes the messages and the queries of the page
    await tester.pump(const Duration(seconds: 10));
    await settle(tester, 5);
    await tester.pumpWidget(const SizedBox());
    await settle(tester, 5);

    return real(tester, () => db.select(db.transactions).get());
  }

  ExchangeRateSelector selector(WidgetTester tester) =>
      tester.widget(find.byType(ExchangeRateSelector));

  group('a transfer between currencies', () {
    testWidgets('gives 50 000 Bs for 100 USD', (tester) async {
      await real(tester, () => addAccount('usd', iniValue: 1000));
      await real(tester, () => addAccount('ves', currency: 'VES'));
      await open(tester, from: 'usd');
      await writeAmount(tester, 100);
      await chooseDestiny(tester, 'ves');

      final transaction = (await save(tester)).single;
      expect(transaction.value, 100);
      expect(transaction.valueInDestiny, closeTo(50000, 0.01));
      expect(transaction.exchangeRateApplied, closeTo(500, 1e-6));
      expect(transaction.exchangeRateSource, 'bcv');
    });

    testWidgets('reads the amount received typed with separators', (
      tester,
    ) async {
      await real(tester, () => addAccount('usd', iniValue: 1000));
      await real(tester, () => addAccount('ves', currency: 'VES'));
      await open(tester, from: 'usd');
      await writeAmount(tester, 100);
      await chooseDestiny(tester, 'ves');
      await tester.enterText(
        find.byType(TransactionValueInDestinyField),
        '52.345,67',
      );
      await settle(tester);

      expect((await save(tester)).single.valueInDestiny, 52345.67);
    });

    testWidgets('gives 100 USD for 50 000 Bs', (tester) async {
      await real(tester, () => addAccount('ves', currency: 'VES'));
      await real(tester, () => addAccount('usd'));
      await open(tester, from: 'ves');
      await writeAmount(tester, 50000);
      await chooseDestiny(tester, 'usd');

      final transaction = (await save(tester)).single;
      expect(transaction.valueInDestiny, closeTo(100, 0.01));
      expect(transaction.exchangeRateApplied, closeTo(1 / 500, 1e-9));
    });

    testWidgets('without bolivars does not use their rate', (tester) async {
      await real(tester, () => addAccount('eur', currency: 'EUR'));
      await real(tester, () => addAccount('usd'));
      await open(tester, from: 'eur');
      await writeAmount(tester, 100);
      await chooseDestiny(tester, 'usd');

      expect((await save(tester)).single.valueInDestiny, closeTo(120, 0.01));
    });

    testWidgets('follows the amount written after choosing the account', (
      tester,
    ) async {
      await real(tester, () => addAccount('usd', iniValue: 1000));
      await real(tester, () => addAccount('ves', currency: 'VES'));
      await open(tester, from: 'usd');
      await writeAmount(tester, 10);
      await chooseDestiny(tester, 'ves');
      await writeAmount(tester, 100);

      expect((await save(tester)).single.valueInDestiny, closeTo(50000, 0.01));
    });

    testWidgets('uses the market or the rate that the user chooses', (
      tester,
    ) async {
      await real(tester, () => addAccount('usd', iniValue: 1000));
      await real(tester, () => addAccount('ves', currency: 'VES'));
      await open(tester, from: 'usd');
      await writeAmount(tester, 100);
      await chooseDestiny(tester, 'ves');

      expect(selector(tester).source, RateSource.bcv);
      selector(tester).onKnownRateSelected(RateSource.paralelo);
      await settle(tester);
      expect(selector(tester).rate, closeTo(600, 1e-6));

      selector(tester).onRateTyped(550);
      await settle(tester);
      expect(selector(tester).source, RateSource.manual);

      final transaction = (await save(tester)).single;
      expect(transaction.valueInDestiny, closeTo(55000, 0.01));
      expect(transaction.exchangeRateApplied, 550);
      expect(transaction.exchangeRateSource, 'manual');
    });

    testWidgets('is not saved without knowing how much arrives', (
      tester,
    ) async {
      await real(tester, () => addAccount('usd', iniValue: 1000));
      await real(tester, () => addAccount('gbp', currency: 'GBP'));
      await open(tester, from: 'usd');
      await writeAmount(tester, 100);
      await chooseDestiny(tester, 'gbp');

      expect(await save(tester), isEmpty);
    });
  });

  testWidgets(
    'changing to an account with the same currency forgets the rate',
    (tester) async {
      await real(tester, () => addAccount('ves', currency: 'VES'));
      await real(tester, () => addAccount('usd'));
      await real(tester, () => addAccount('ves2', currency: 'VES'));
      await open(tester, from: 'ves');
      await writeAmount(tester, 50000);
      await chooseDestiny(tester, 'usd');
      await chooseDestiny(tester, 'ves2');

      final transaction = (await save(tester)).single;
      expect(transaction.valueInDestiny, isNull);
      expect(transaction.exchangeRateApplied, isNull);
      expect(transaction.exchangeRateSource, isNull);

      final received = await real(
        tester,
        () => AccountService.instance
            .getAccountsMoney(
              accountIds: ['ves2'],
              convertToPreferredCurrency: false,
            )
            .first,
      );
      expect(received, 50000);
    },
  );

  testWidgets('a transfer needs two different accounts', (tester) async {
    await real(tester, () => addAccount('a'));
    await real(tester, () => addAccount('b'));
    await open(tester, from: 'a');
    await writeAmount(tester, 10);
    await chooseDestiny(tester, 'a');

    expect(await save(tester), isEmpty);
  });

  group('an expense in other currency', () {
    testWidgets('saves how much it was worth in the preferred one', (
      tester,
    ) async {
      await real(tester, () => addAccount('ves', currency: 'VES'));
      await real(
        tester,
        () => addTransaction(
          'e',
          -4000,
          account: 'ves',
          rateApplied: 1 / 40,
          rateSource: 'bcv',
          rateCurrency: 'USD',
        ),
      );
      await open(tester, edit: 'e');
      await writeAmount(tester, 5000);

      final transaction = (await save(tester)).single;
      expect(transaction.value, -5000);
      // The rate of that day is not the one that was saved, but the user has
      // not asked to change it
      expect(transaction.exchangeRateApplied, closeTo(1 / 40, 1e-9));
      expect(transaction.exchangeRateSource, 'bcv');
    });
  });

  group('editing after changing the preferred currency', () {
    /// An expense of 100 from [account] with a rate saved toward [currency]
    Future<TransactionInDB> edit(
      WidgetTester tester,
      String account, {
      required double rate,
      required String currency,
    }) async {
      await real(
        tester,
        () => addTransaction(
          'e',
          -100,
          account: account,
          rateApplied: rate,
          rateSource: 'manual',
          rateCurrency: currency,
        ),
      );
      await open(tester, edit: 'e');
      await writeAmount(tester, 200);

      return (await save(tester)).single;
    }

    testWidgets('keeps the rate of an account that no longer needs one', (
      tester,
    ) async {
      await real(tester, () => addAccount('usd', iniValue: 1000));

      // Saved while the bolivar was the preferred one
      final transaction = await edit(tester, 'usd', rate: 450, currency: 'VES');

      expect(transaction.value, -200);
      expect(transaction.exchangeRateApplied, 450);
      expect(transaction.exchangeRateCurrency, 'VES');
    });

    testWidgets('does not take a rate toward another currency', (tester) async {
      await real(
        tester,
        () => addAccount('eur', currency: 'EUR', iniValue: 1000),
      );

      // 1 EUR was 600 Bs then, and now the preferred one is the dollar
      final transaction = await edit(tester, 'eur', rate: 600, currency: 'VES');

      expect(transaction.exchangeRateApplied, closeTo(1.2, 1e-9));
      expect(transaction.exchangeRateCurrency, 'USD');
    });
  });

  group('editing', () {
    testWidgets('changes both sides of a transfer in the same currency', (
      tester,
    ) async {
      await real(tester, () => addAccount('a', iniValue: 1000));
      await real(tester, () => addAccount('b'));
      await real(
        tester,
        () => addTransaction(
          't',
          100,
          account: 'a',
          to: 'b',
          valueInDestiny: 100,
        ),
      );
      await open(tester, edit: 't');
      await writeAmount(tester, 200);
      await save(tester);

      final total = await real(
        tester,
        () => AccountService.instance.getAccountsMoney().first,
      );
      expect(total, closeTo(1000, 1e-6));
    });

    testWidgets('does not lose what the form does not show', (tester) async {
      late final TransactionInDB original;

      await real(tester, () => addAccount('a'));
      await real(tester, () async {
        await db
            .into(db.debts)
            .insert(
              DebtInDB(
                id: 'debt',
                name: 'debt',
                type: DebtDirection.lent,
                iconId: 'wallet',
                currencyId: 'USD',
                initialAmount: 100,
                startDate: DateTime(2020),
              ),
            );

        final transaction = await addTransaction('t', 50, account: 'a');
        original = transaction.copyWith(
          debtId: const Value('debt'),
          locAddress: const Value('somewhere'),
          locLatitude: const Value(10),
          locLongitude: const Value(-66),
          isHidden: true,
        );
        await db.update(db.transactions).replace(original);
      });
      await open(tester, edit: 't');

      final edited = (await save(tester)).single;
      expect(edited.modifiedAt, isNotNull);
      expect(
        edited.copyWith(modifiedAt: const Value(null)),
        original.copyWith(date: edited.date, createdAt: edited.createdAt),
      );
      expect(edited.createdAt, original.createdAt);
      expect(edited.date.difference(original.date).inMinutes, 0);
    });
  });
}
