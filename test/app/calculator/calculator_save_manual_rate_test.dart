import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_database.dart';
import 'calculator_support.dart';

void main() {
  useCalculatorEnvironment();
  setUpAll(loadRates);

  /// Types 1 [currency] = 490 VES and saves it.
  Future<void> save(WidgetTester tester, String currency) async {
    await openCalculator(tester);
    await pickCurrency(tester, currency, top: true);
    await typeManualRate(tester, '490');
    await tester.tap(find.byIcon(Icons.save_outlined));
    await settle(tester);

    if (find.byIcon(Icons.save).evaluate().isNotEmpty) {
      await tester.tap(find.byIcon(Icons.save));
      await settle(tester);
    }
    await closeCalculator(tester);
  }

  for (final preferred in ['USD', 'VES']) {
    for (final currency in ['USD', 'USDT']) {
      // From USDT to VES it is a rate of USDT, that needs the one of the dollar
      if (preferred == 'VES' && currency == 'USDT') continue;

      testWidgets('saves the rate of $currency, preferring $preferred', (
        tester,
      ) async {
        await tester.runAsync(() async {
          await setPreferences(currency: preferred);
          await addRate(300);
        });
        await save(tester, currency);

        final rates = await tester.runAsync(db.select(db.exchangeRates).get);
        expect(rates, hasLength(2), reason: 'the official one stays');

        final manual = rates!.singleWhere((rate) => rate.source == 'manual');
        expect(manual.currencyCode, 'VES');
        expect(manual.exchangeRate, closeTo(1 / 490, 1e-9));
      });
    }
  }

  testWidgets('does not save a rate that is not of the preferred currency', (
    tester,
  ) async {
    await save(tester, 'EUR');

    expect(await tester.runAsync(db.select(db.exchangeRates).get), isEmpty);
  });
}
