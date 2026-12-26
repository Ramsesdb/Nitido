import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/currencies/exchange_rate_details.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/currency/currency_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/debt/debt_direction.enum.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../support/app_database.dart';
import '../support/app_pages_widgets.dart';

void main() {
  useAppDatabase();

  final service = CurrencyService.instance;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    await db
        .into(db.currencies)
        .insertOnConflictUpdate(
          const CurrencyInDB(
            code: 'XTK',
            symbol: 'XTK',
            name: 'Token',
            decimalPlaces: 2,
            isDefault: false,
            type: 1,
          ),
        );
    await UserSettingService.instance.setItem(
      SettingKey.secondaryCurrency,
      'VES',
    );
  });

  Future<bool> exists() async =>
      await service.getCurrencyByCode('XTK').first != null;

  test('a currency without use is deleted, with its rates', () async {
    await addRate(2, currency: 'XTK');

    await service.deleteCurrency('XTK');

    expect(await exists(), isFalse);
    expect(await db.select(db.exchangeRates).get(), isEmpty);
  });

  test('the one of an account is not', () async {
    await addAccount('exchange', currency: 'XTK');
    await addTransaction('1', -10, account: 'exchange');

    await expectLater(service.deleteCurrency('XTK'), throwsStateError);

    expect(await exists(), isTrue);
    expect(await db.select(db.accounts).get(), hasLength(1));
    expect(await db.select(db.transactions).get(), hasLength(1));
  });

  test('the one of a debt is not', () async {
    await db
        .into(db.debts)
        .insert(
          DebtInDB(
            id: 'debt',
            name: 'debt',
            type: DebtDirection.values.first,
            iconId: 'wallet',
            currencyId: 'XTK',
            initialAmount: 10,
            startDate: DateTime(2026),
          ),
        );

    await expectLater(service.deleteCurrency('XTK'), throwsStateError);
    expect(await db.select(db.debts).get(), hasLength(1));
  });

  for (final key in [
    SettingKey.preferredCurrency,
    SettingKey.secondaryCurrency,
  ]) {
    test('the ${key.name} is not', () async {
      await UserSettingService.instance.setItem(key, 'XTK');

      await expectLater(service.deleteCurrency('XTK'), throwsStateError);
      expect(await exists(), isTrue);
    });
  }

  testWidgets('the page names the accounts, except the hidden ones', (
    tester,
  ) async {
    await real(tester, () async {
      await addAccount('exchange', currency: 'XTK');
      await addAccount('secret', currency: 'XTK', type: AccountType.saving);
      await HiddenModeService.instance.setPin('123456');
    });
    final currency = await real(
      tester,
      () async => (await service.getCurrencyByCode('XTK').first)!,
    );

    await pumpApp(tester, ExchangeRateDetailsPage(currency: currency));
    await tester.tap(find.byIcon(Icons.more_vert).first);
    await settle(tester);
    await tester.tap(find.text(t.ui_actions.delete).last);
    await settle(tester);

    expect(find.text(t.currencies.currency_form.in_use), findsOneWidget);
    expect(
      find.text(t.currencies.currency_form.in_use_accounts(names: 'exchange')),
      findsOneWidget,
    );
    expect(await real(tester, exists), isTrue);

    await closeApp(tester);
  });
}
