import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/home/dashboard.page.dart';
import 'package:nitido/app/home/dashboard_widgets/defaults.dart';
import 'package:nitido/app/home/dashboard_widgets/registry_bootstrap.dart';
import 'package:nitido/app/home/dashboard_widgets/services/dashboard_layout_service.dart';
import 'package:nitido/app/home/widgets/income_or_expense_card.dart';

import '../../support/app_database.dart';
import '../../support/widgets.dart';

void main() {
  useAppDatabaseInWidgets();

  setUpAll(() async {
    registerDashboardWidgets();

    // With the font of the tests everything is wider
    final loader = FontLoader('Nunito');
    for (final file in Directory('assets/fonts/Nunito').listSync()) {
      if (file is! File || !file.path.endsWith('.ttf')) continue;
      loader.addFont(file.readAsBytes().then(ByteData.sublistView));
    }
    await loader.load();
  });

  setUp(() async {
    DashboardLayoutService.instance.save(DashboardLayoutDefaults.fallback());
    await DashboardLayoutService.instance.flush();
  });

  Future<void> showDashboard(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(wrapWithApp(const DashboardPage()));
    await settle(tester);
  }

  String expenseCard(WidgetTester tester) =>
      textOf(tester, find.byType(IncomeOrExpenseCard).first);

  testWidgets('the income and expense cards follow the chosen rate', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await addAccount('ves', currency: 'VES');
      await addRate(100);
      await addRate(200, source: 'paralelo');
      await addTransaction(
        'expense',
        -10000,
        account: 'ves',
        date: DateTime.now(),
      );
    });
    await showDashboard(tester);
    expect(expenseCard(tester), contains(r'$100'));

    await tester.tap(find.text('Paralelo').first);
    await settle(tester);

    expect(expenseCard(tester), contains(r'$50'));
    await unmount(tester);
  });
}
