import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/common/widgets/user_avatar_display.dart';
import 'package:nitido/app/home/dashboard.page.dart';
import 'package:nitido/app/home/dashboard_widgets/defaults.dart';
import 'package:nitido/app/home/dashboard_widgets/edit/accounts_config_sheet.dart';
import 'package:nitido/app/home/dashboard_widgets/models/dashboard_layout.dart';
import 'package:nitido/app/home/dashboard_widgets/models/migrator.dart';
import 'package:nitido/app/home/dashboard_widgets/models/widget_descriptor.dart';
import 'package:nitido/app/home/dashboard_widgets/registry_bootstrap.dart';
import 'package:nitido/app/home/dashboard_widgets/services/dashboard_layout_service.dart';
import 'package:nitido/app/home/dashboard_widgets/widgets/quick_use_widget.dart';
import 'package:nitido/app/home/dashboard_widgets/widgets/recent_transactions_widget.dart';
import 'package:nitido/app/home/dashboard_widgets/widgets/total_balance_summary_widget.dart';
import 'package:nitido/app/home/widgets/account_list_card.dart';
import 'package:nitido/app/home/widgets/balance_history_chart.dart';
import 'package:nitido/app/home/widgets/converted_amount.dart';
import 'package:nitido/app/home/widgets/horizontal_scrollable_account_list.dart';
import 'package:nitido/app/home/widgets/income_or_expense_card.dart';
import 'package:nitido/app/layout/page_context.dart';
import 'package:nitido/app/settings/widgets/pin_modal.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/private_mode_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/date-utils/date_period.dart';
import 'package:nitido/core/models/date-utils/date_period_state.dart';
import 'package:nitido/core/presentation/widgets/card_with_header.dart';
import 'package:nitido/core/presentation/widgets/choice_pills.dart';
import 'package:nitido/core/presentation/widgets/trending_value.dart';

import '../../support/app_database.dart';
import '../../support/hidden_mode.dart';
import '../../support/widgets.dart';

/// The label of the chosen period of the dashboard
String _chosenPeriod(WidgetTester tester) {
  final pills = tester.widget<ChoicePills<int>>(find.byType(ChoicePills<int>));

  return pills.options
      .firstWhere((option) => option.value == pills.selected)
      .label;
}

BalanceHistoryChart _chart(WidgetTester tester) =>
    tester.widget(find.byType(BalanceHistoryChart));

/// Closes the account, or reopens it without a [date]
Future<void> _setClosingDate(String id, DateTime? date) =>
    (db.update(db.accounts)..where((a) => a.id.equals(id))).write(
      AccountsCompanion(closingDate: Value(date)),
    );

Future<void> _saveLayout(List<WidgetDescriptor> widgets) async {
  DashboardLayoutService.instance.save(
    DashboardLayout(
      schemaVersion: DashboardLayout.currentSchemaVersion,
      widgets: widgets,
    ),
  );
  await DashboardLayoutService.instance.flush();
}

/// Saves a dashboard with only the accounts, without the view mode, like the
/// ones of the previous versions
Future<WidgetDescriptor> _saveAccountsLayout() async {
  final descriptor = WidgetDescriptor.create(
    type: WidgetType.accountCarousel,
    size: WidgetSize.fullWidth,
    config: const {'accountIds': null},
  );
  await _saveLayout([...DashboardLayoutMigrator.topWidgets(), descriptor]);

  return descriptor;
}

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
    await AppDataService.instance.setItem(
      AppDataKey.lastDashboardDatePeriod,
      null,
    );
    // The layout is shared, and some tests change it
    await _saveLayout(DashboardLayoutDefaults.fallback().widgets);
  });

  // Like in the app, where the tabs have the + button
  const dashboard = PageContext(isInTabs: true, child: DashboardPage());

  Future<void> showDashboard(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(wrapWithApp(dashboard));
    await settle(tester);
  }

  testWidgets('the dashboard remembers the chosen period', (tester) async {
    await tester.runAsync(() => addAccount('usd', iniValue: 100));
    await showDashboard(tester);
    final first = _chosenPeriod(tester);

    await tester.tap(find.text('6M'));
    await settle(tester);
    await unmount(tester);
    await showDashboard(tester);
    final again = _chosenPeriod(tester);
    await unmount(tester);

    expect(first, '1M');
    expect(again, '6M');
  });

  testWidgets('the chart ends at the total, and the pill is its change', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await addAccount('usd', iniValue: 100);
      await addAccount('ves', currency: 'VES', iniValue: 48500);
      await addRate(485, date: DateTime(2025));
      await addRate(970, date: DateTime(2025), source: 'paralelo');
      await addTransaction('spent', -40, account: 'usd', date: DateTime.now());
    });
    await tester.pumpWidget(
      wrapWithApp(
        TotalBalanceSummaryWidget(
          dateRangeService: const DatePeriodState(),
          rateSource: 'paralelo',
          onRateSourceChanged: (_) {},
          showChart: true,
        ),
      ),
    );
    await settle(tester);
    final chart = _chart(tester);
    final pill = tester.widget<TrendingValue>(find.byType(TrendingValue));
    final total = textOf(tester, find.byType(ConvertedAmountText).first);
    await unmount(tester);

    // 100 dollars and 48,500 bolivars at 970, and 40 dollars spent
    expect(chart.values.first, closeTo(150, 1e-6));
    expect(chart.values.last, closeTo(110, 1e-6));
    expect(total, contains(r'$110'));
    expect(pill.value, closeTo(-40, 1e-6));
    expect(pill.percentage, closeTo(-40 / 150, 1e-6));
  });

  Widget balanceWithChart() => wrapWithApp(
    TotalBalanceSummaryWidget(
      dateRangeService: const DatePeriodState(),
      rateSource: 'bcv',
      onRateSourceChanged: (_) {},
      showChart: true,
    ),
  );

  testWidgets('closing an emptied account does not look like a gain', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await addAccount('old', iniValue: 1000);
      await addAccount('main', iniValue: 500);
    });
    await tester.pumpWidget(balanceWithChart());
    await settle(tester);

    // With the home still there, all the money is moved and the account closed
    await tester.runAsync(() async {
      await addTransaction(
        'move',
        1000,
        account: 'old',
        to: 'main',
        date: DateTime.now(),
      );
      await _setClosingDate('old', DateTime.now());
    });
    await settle(tester);
    final values = _chart(tester).values;
    final pill = tester.widget<TrendingValue>(find.byType(TrendingValue));
    final total = textOf(tester, find.byType(ConvertedAmountText).first);
    await unmount(tester);

    expect(values, everyElement(closeTo(1500, 1e-6)));
    expect(pill.value, closeTo(0, 1e-6));
    expect(total, contains(r'$1,500'));
  });

  testWidgets('a reopened account counts again', (tester) async {
    await tester.runAsync(() async {
      // With money, like after changing an old transaction of it
      await addAccount('closed', iniValue: 400);
      await _setClosingDate('closed', DateTime(2021));
      await addAccount('main', iniValue: 100);
    });
    await tester.pumpWidget(balanceWithChart());
    await settle(tester);
    final closed = _chart(tester).values.last;

    await tester.runAsync(() => _setClosingDate('closed', null));
    await settle(tester);
    final values = _chart(tester).values;
    final total = textOf(tester, find.byType(ConvertedAmountText).first);
    await unmount(tester);

    expect(closed, closeTo(100, 1e-6));
    expect(values, everyElement(closeTo(500, 1e-6)));
    expect(total, contains(r'$500'));
  });

  testWidgets('there is no percentage without money before', (tester) async {
    await tester.runAsync(() => addAccount('usd'));
    await tester.pumpWidget(
      wrapWithApp(
        TotalBalanceSummaryWidget(
          dateRangeService: const DatePeriodState(),
          rateSource: 'bcv',
          onRateSourceChanged: (_) {},
          showChart: true,
        ),
      ),
    );
    await settle(tester);
    final charts = find.byType(BalanceHistoryChart).evaluate().length;
    final pills = find.byType(TrendingValue).evaluate().length;
    await unmount(tester);

    expect(charts, 1);
    expect(pills, 0);
  });

  testWidgets('each period is compared with the rate of its last day', (
    tester,
  ) async {
    final now = DateTime.now();
    final before = DateTime(now.year, now.month - 2);
    final shown = DateTime(now.year, now.month - 1);

    await tester.runAsync(() async {
      await addAccount('ves', currency: 'VES');
      // The rate changes the first day of the month that is shown
      await addRate(400, date: before);
      await addRate(500, date: shown);
      await addTransaction(
        'before',
        -4000,
        account: 'ves',
        date: before.add(const Duration(days: 9)),
      );
      await addTransaction(
        'shown',
        -2500,
        account: 'ves',
        date: shown.add(const Duration(days: 9)),
      );
    });
    await tester.pumpWidget(
      wrapWithApp(
        const IncomeExpenseCards(
          periodState: DatePeriodState(periodModifier: -1),
        ),
      ),
    );
    await settle(tester);
    final pills = tester.widgetList<TrendingValue>(find.byType(TrendingValue));
    final changes = [
      for (final pill in pills) (pill.percentage!, pill.inverse),
    ];
    await unmount(tester);

    // From 10 to 5 dollars spent, and nothing to compare the incomes with
    expect(changes, hasLength(1));
    expect(changes.single.$1, closeTo(-0.5, 1e-6));
    expect(changes.single.$2, isTrue);
  });

  testWidgets('there is no change of money without a rate', (tester) async {
    final now = DateTime.now();

    await tester.runAsync(() async {
      await addAccount('eur', currency: 'EUR');
      await addTransaction(
        'before',
        -20,
        account: 'eur',
        date: DateTime(now.year, now.month - 1),
      );
      await addTransaction(
        'now',
        -10,
        account: 'eur',
        date: DateTime(now.year, now.month),
      );
    });
    await tester.pumpWidget(
      wrapWithApp(const IncomeExpenseCards(periodState: DatePeriodState())),
    );
    await settle(tester);
    final pills = tester.widgetList(find.byType(TrendingValue)).length;
    final warnings = tester.widgetList(find.byType(MissingRateHint)).length;
    await unmount(tester);

    expect(pills, 0);
    expect(warnings, greaterThan(0));
  });

  testWidgets('the accounts are a list, or a carousel if chosen', (
    tester,
  ) async {
    late WidgetDescriptor descriptor;
    await tester.runAsync(() async {
      descriptor = await _saveAccountsLayout();
      await addAccount('cash', iniValue: 100);
      await addAccount(
        'bank',
        currency: 'VES',
        iniValue: 48500,
        type: AccountType.saving,
      );
    });
    await showDashboard(tester);
    final list = textOf(tester, find.byType(AccountListCard));
    await unmount(tester);

    await tester.pumpWidget(
      wrapWithApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              builder: (_) => AccountsConfigSheet(descriptor: descriptor),
            ),
            child: const Text('config'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('config'));
    await settle(tester);
    await tester.tap(find.text('Carrusel'));
    await settle(tester);
    await unmount(tester);
    await showDashboard(tester);
    final carousels = find
        .byType(HorizontalScrollableAccountList)
        .evaluate()
        .length;
    await unmount(tester);

    expect(list, contains('Mis cuentas|Crear cuenta'));
    expect(list, contains(r'cash|USD|$100.00'));
    expect(list, contains('bank|VES · Cuenta de ahorros|Bs.S48,500.00'));
    expect(carousels, 1);
  });

  testWidgets('nothing overflows on a narrow screen with big text', (
    tester,
  ) async {
    await tester.runAsync(() async {
      // Every widget that can be added to the dashboard
      await _saveLayout([
        for (final type in WidgetType.values)
          WidgetDescriptor.create(type: type, size: WidgetSize.fullWidth),
      ]);
      await addAccount('Cuenta de nómina en bolívares', currency: 'VES');
      await addAccount('Ahorros para las vacaciones', iniValue: 1234567.89);
      await addRate(486.4);
      await addRate(561.2, source: 'paralelo');
      await addTransaction(
        'spent',
        -125000.55,
        account: 'Cuenta de nómina en bolívares',
      );
    });
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 2400);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(wrapWithApp(dashboard, textScale: 1.3));
    await settle(tester);
    final error = tester.takeException();
    await unmount(tester);

    expect(error, isNull);
  });

  testWidgets('the quick actions do not split a word with big text', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapWithApp(
        QuickUseWidget(
          descriptor: WidgetDescriptor.create(
            type: WidgetType.quickUse,
            size: WidgetSize.fullWidth,
            config: const {
              'chips': ['goToCalculator'],
            },
          ),
        ),
        textScale: 1.3,
      ),
    );
    await settle(tester);
    final word = tester.getSize(find.text('Calculadora')).height;
    final oneLine = tester.getSize(find.text('Más')).height;
    await unmount(tester);

    expect(word, oneLine);
  });

  testWidgets('the last transactions link to all only when there are more', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await addAccount('usd', iniValue: 100);
      await addTransaction('one', -1, account: 'usd');
      await addTransaction('two', -1, account: 'usd');
    });
    await tester.pumpWidget(
      wrapWithApp(
        const SingleChildScrollView(child: RecentTransactionsWidget(limit: 2)),
      ),
    );
    await settle(tester);
    final exact = find.byType(CardHeaderAction).evaluate().length;
    await tester.runAsync(() => addTransaction('three', -1, account: 'usd'));
    await settle(tester);
    final more = find.byType(CardHeaderAction).evaluate().length;
    await unmount(tester);

    expect(exact, 0);
    expect(more, 1);
  });

  testWidgets('pulling the dashboard downloads the rates', (tester) async {
    await tester.runAsync(() => addAccount('usd', iniValue: 100));
    await showDashboard(tester);
    // There is no connection in the tests
    final result = find.text(
      'No se pudieron actualizar las tasas. Revisa tu conexión',
    );
    final before = result.evaluate().length;

    await tester.fling(
      find.byType(SingleChildScrollView).first,
      const Offset(0, 400),
      1000,
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);
    final after = result.evaluate().length;
    // Let the message go
    await tester.pump(const Duration(seconds: 10));
    await unmount(tester);

    expect(before, 0);
    expect(after, 1);
  });

  testWidgets('a long press on the avatar asks to unlock Hidden Mode', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await addAccount('usd', iniValue: 100);
      await enableHiddenMode();
    });
    addTearDown(HiddenModeService.instance.unlockWithBiometric);
    await showDashboard(tester);

    await tester.longPress(find.byType(UserAvatarDisplay));
    await settle(tester);
    final asked = find.byType(PinModal).evaluate().length;
    await unmount(tester);

    expect(asked, 1);
  });

  testWidgets('the chart does not show figures in the private mode', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await addAccount('usd', iniValue: 100);
      await PrivateModeService.instance.setPrivateMode(true);
    });
    addTearDown(() => PrivateModeService.instance.setPrivateMode(false));
    await showDashboard(tester);
    final chart = tester.widget<LineChart>(find.byType(LineChart));
    await unmount(tester);

    expect(chart.data.lineTouchData.enabled, isFalse);
  });

  testWidgets('Hidden Mode keeps the whole history and the savings out', (
    tester,
  ) async {
    final hiddenMode = HiddenModeService.instance;
    await tester.runAsync(() async {
      await addAccount('normal', iniValue: 100);
      await addAccount('saving', iniValue: 900, type: AccountType.saving);
      await AppDataService.instance.setItem(
        AppDataKey.lastDashboardDatePeriod,
        const DatePeriod.allTime().toJson(),
      );
      await enableHiddenMode();
    });
    addTearDown(hiddenMode.unlockWithBiometric);
    await tester.runAsync(_saveAccountsLayout);

    await showDashboard(tester);
    final lockedAccounts = textOf(tester, find.byType(AccountListCard));
    final offersEverything = find.text('MAX').evaluate().isNotEmpty;
    final lockedPeriod = _chosenPeriod(tester);
    final locked = _chart(tester).values.last;

    hiddenMode.unlockWithBiometric();
    await settle(tester);
    final unlockedPeriod = _chosenPeriod(tester);
    final unlocked = _chart(tester).values.last;
    await unmount(tester);

    expect(lockedAccounts, contains('normal'));
    expect(lockedAccounts, isNot(contains('saving')));
    expect(offersEverything, isFalse);
    expect(lockedPeriod, '1M');
    expect(locked, 100);
    // The chosen period comes back
    expect(unlockedPeriod, 'MAX');
    expect(unlocked, 1000);
  });
}
