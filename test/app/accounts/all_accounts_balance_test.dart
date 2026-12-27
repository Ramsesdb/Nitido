import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/accounts/all_accounts_balance.dart';
import 'package:nitido/core/database/services/account/balance_correction_service.dart';
import 'package:nitido/core/presentation/widgets/animated_progress_bar.dart';
import 'package:nitido/core/presentation/widgets/card_with_header.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../../support/app_database.dart';
import '../../support/widgets.dart';

void main() {
  useAppDatabaseInWidgets();

  Future<({String byAccount, String byCurrency, List<double> shares})> show(
    WidgetTester tester, {
    required bool withRate,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 3000);
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await addAccount('a', iniValue: 500);
      await addAccount('b', iniValue: 250);
      await addAccount('c', currency: 'VES', iniValue: 120000);
      if (withRate) await addRate(480);
    });
    await tester.pumpWidget(
      wrapWithApp(
        SingleChildScrollView(
          child: AllAccountBalancePage(date: DateTime.now()),
        ),
      ),
    );
    await settle(tester);
    final cards = find.byType(CardWithHeader);
    final result = (
      byAccount: textOf(tester, cards.first),
      byCurrency: textOf(tester, cards.last),
      shares: tester
          .widgetList<AnimatedProgressBar>(
            find.descendant(
              of: cards.last,
              matching: find.byType(AnimatedProgressBar),
            ),
          )
          .map((bar) => bar.value!)
          .toList(),
    );
    await unmount(tester);

    return result;
  }

  testWidgets('shows how much money there is in each currency', (tester) async {
    final shown = await show(tester, withRate: true);

    expect(shown.byCurrency, contains(r'$750'));
    expect(shown.byCurrency, contains('Bs.S120,000'));
    expect(shown.byCurrency, contains(r'$250'));
    expect(shown.shares, [0.75, 0.25]);
  });

  testWidgets('a big converted amount fits with big text', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await setCurrencyMode('dual', 'VES', 'USD');
      await addAccount('a', iniValue: 123456789);
      await addRate(480);
    });

    // An overflow fails the test by itself
    await tester.pumpWidget(
      wrapWithApp(
        SingleChildScrollView(
          child: AllAccountBalancePage(date: DateTime.now()),
        ),
        textScale: 2,
      ),
    );
    await settle(tester);

    expect(textOf(tester), contains('≈ '));
    await unmount(tester);
  });

  testWidgets('a balance corrected while it is shown is updated', (
    tester,
  ) async {
    await tester.runAsync(() => addAccount('a', iniValue: 100));
    await tester.pumpWidget(
      wrapWithApp(
        SingleChildScrollView(
          child: AllAccountBalancePage(date: DateTime.now()),
        ),
      ),
    );
    await settle(tester);
    await tester.runAsync(
      () => BalanceCorrectionService.instance.add('a', 555),
    );
    await settle(tester);
    final shown = textOf(tester);
    await unmount(tester);

    expect(shown, contains(r'$555'));
  });

  testWidgets('without a rate, the money is not compared', (tester) async {
    final shown = await show(tester, withRate: false);

    for (final text in [shown.byAccount, shown.byCurrency]) {
      expect(text, contains('Bs.S120,000'));
      expect(text, contains(t.currencies.exchange_rate_not_available));
    }
    expect(shown.shares, [1]);
  });
}
