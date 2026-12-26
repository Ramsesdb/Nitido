import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/home/dashboard_widgets/widgets/income_expense_period_widget.dart';
import 'package:nitido/core/models/date-utils/date_period_state.dart';

import '../../../support/app_database.dart';
import '../../../support/widgets.dart';

void main() {
  useAppDatabaseInWidgets();

  Future<String> show(
    WidgetTester tester, {
    List<String>? accountIds,
    List<String>? categoryIds,
    bool isLoading = false,
  }) async {
    await tester.pumpWidget(
      wrapWithApp(
        IncomeExpensePeriodWidget(
          dateRangeService: const DatePeriodState(),
          mode: IncomeExpensePeriodMode.income,
          accountIds: accountIds,
          categoryIds: categoryIds,
          isLoading: isLoading,
        ),
      ),
    );
    await settle(tester);
    final text = textOf(tester);
    final hints = tester
        .widgetList<Tooltip>(find.byType(Tooltip))
        .map((tooltip) => tooltip.message)
        .toList();
    await unmount(tester);

    return [text, ...hints].join('|');
  }

  Future<void> seed({bool withRate = true}) async {
    await addAccount('usd');
    await addAccount('ves', currency: 'VES');
    // Now, to be always in the current month
    await addTransaction('a', 100, account: 'usd', date: DateTime.now());
    await addTransaction('b', 48500, account: 'ves', date: DateTime.now());
    if (withRate) await addRate(485);
  }

  testWidgets('shows both currencies in the dual mode', (tester) async {
    await tester.runAsync(seed);
    final text = await show(tester);

    expect(text, contains(r'$200'));
    expect(text, contains('Bs.S97,000'));
  });

  testWidgets('uses the currency of the mode', (tester) async {
    await tester.runAsync(() async {
      await seed();
      await setCurrencyMode('single_usd', 'VES');
    });
    final text = await show(tester);

    expect(text, contains(r'$200'));
    expect(text, isNot(contains('Bs')));
  });

  testWidgets('warns when some money is not in the total', (tester) async {
    await tester.runAsync(() => seed(withRate: false));
    final text = await show(tester);

    expect(text, contains(r'$100'));
    expect(text, contains('Sin tasa de cambio para VES'));
  });

  testWidgets('no accounts is not the same as all the accounts', (
    tester,
  ) async {
    await tester.runAsync(seed);

    expect(await show(tester, accountIds: []), contains(r'$0'));
    expect(await show(tester, accountIds: ['usd']), contains(r'$100'));
    expect(await show(tester, categoryIds: []), contains(r'$200'));
  });

  testWidgets('shows nothing until it knows the visible accounts', (
    tester,
  ) async {
    await tester.runAsync(seed);

    expect(await show(tester, isLoading: true), isNot(contains(r'$')));
  });
}
