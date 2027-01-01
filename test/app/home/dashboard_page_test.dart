import 'dart:io';

import 'package:drift/drift.dart' show QueryExecutor, QueryInterceptor;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/home/dashboard.page.dart';
import 'package:nitido/app/home/dashboard_widgets/defaults.dart';
import 'package:nitido/app/home/dashboard_widgets/models/dashboard_layout.dart';
import 'package:nitido/app/home/dashboard_widgets/models/widget_descriptor.dart';
import 'package:nitido/app/home/dashboard_widgets/registry_bootstrap.dart';
import 'package:nitido/app/home/dashboard_widgets/services/dashboard_layout_service.dart';
import 'package:nitido/app/home/widgets/horizontal_scrollable_account_list.dart';
import 'package:nitido/app/home/widgets/income_or_expense_card.dart';
import 'package:nitido/core/models/date-utils/date_period_state.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';

import '../../support/app_database.dart';
import '../../support/widgets.dart';

class _SelectCounter extends QueryInterceptor {
  int count = 0;

  int take() {
    final result = count;
    count = 0;
    return result;
  }

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    count++;
    return super.runSelect(executor, statement, args);
  }
}

/// Same as the month period of the app, whose dates depend on the clock, with a
/// clock that the test can move.
class _MonthOfClock extends DatePeriodState {
  const _MonthOfClock();

  static DateTime now = DateTime(2025, 12, 31, 22);

  @override
  (DateTime?, DateTime?) getDates({int? periodModifier}) =>
      (DateTime(now.year, now.month), DateTime(now.year, now.month + 1));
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

  Future<void> seed(double money) async {
    DashboardLayoutService.instance.save(DashboardLayoutDefaults.fallback());
    await DashboardLayoutService.instance.flush();
    await addAccount('usd', iniValue: 10);
    await addRate(485);
    await addTransaction('income', money, account: 'usd', date: DateTime.now());
    await addTransaction(
      'expense',
      -money,
      account: 'usd',
      date: DateTime.now(),
    );
  }

  for (final width in [320.0, 360.0, 411.0, 800.0]) {
    for (final scale in [1.0, 1.3]) {
      for (final money in [1500.0, 1500000.0]) {
        testWidgets('fits in $width dp, with $money USD and text x$scale', (
          tester,
        ) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(width, 900);
          addTearDown(tester.view.reset);
          await tester.runAsync(() => seed(money));

          final errors = <String>[];
          final onError = FlutterError.onError;
          FlutterError.onError = (details) => errors.add(details.toString());
          await tester.pumpWidget(
            wrapWithApp(const DashboardPage(), textScale: scale),
          );
          await settle(tester);
          FlutterError.onError = onError;
          final text = textOf(tester);
          await unmount(tester);

          expect(errors, isEmpty);
          // Only the millions are shortened
          expect(text, contains(money == 1500 ? r'$1,500' : r'$1.50M'));
          expect(text, isNot(contains('Welcome')));
        });
      }
    }
  }

  for (final comesBack in [true, false]) {
    testWidgets('shows the new month when the month changes with the app open, '
        '${comesBack ? 'coming back to it' : 'refreshing'}', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(411, 900);
      addTearDown(tester.view.reset);
      _MonthOfClock.now = DateTime(2025, 12, 31, 22);

      await tester.runAsync(() async {
        DashboardLayoutService.instance.save(
          DashboardLayout(
            schemaVersion: DashboardLayout.currentSchemaVersion,
            widgets: [
              for (final size in WidgetSize.values)
                WidgetDescriptor.create(
                  type: WidgetType.incomeExpensePeriod,
                  size: size,
                  config: const {'mode': 'both'},
                ),
            ],
          ),
        );
        await DashboardLayoutService.instance.flush();
        await addAccount('usd', iniValue: 10000, date: DateTime(2025));
        await addTransaction(
          'december',
          -700,
          account: 'usd',
          date: DateTime(2025, 12, 10),
        );
        await addTransaction(
          'january',
          -33,
          account: 'usd',
          date: DateTime(2026, 1, 2, 8),
        );
      });
      await tester.pumpWidget(wrapWithApp(const DashboardPage()));
      final dynamic page = tester.state(find.byType(DashboardPage));
      page.dateRangeService = const _MonthOfClock();
      // ignore: invalid_use_of_protected_member
      page.setState(() {});
      await settle(tester);
      final december = textOf(tester, find.byType(IncomeOrExpenseCard));

      _MonthOfClock.now = DateTime(2026, 1, 2, 9);
      if (comesBack) {
        for (final state in [
          AppLifecycleState.inactive,
          AppLifecycleState.hidden,
          AppLifecycleState.paused,
          AppLifecycleState.hidden,
          AppLifecycleState.inactive,
          AppLifecycleState.resumed,
        ]) {
          tester.binding.handleAppLifecycleStateChanged(state);
        }
      } else {
        await tester.drag(
          find.byType(SingleChildScrollView).first,
          const Offset(0, 400),
        );
      }
      await settle(tester, 20);
      final january = textOf(tester, find.byType(IncomeOrExpenseCard));
      await unmount(tester);

      // In both widgets
      expect(r'$700'.allMatches(december), hasLength(2));
      expect(r'$33'.allMatches(december), isEmpty);
      expect(r'$33'.allMatches(january), hasLength(2));
      expect(r'$700'.allMatches(january), isEmpty);
    });
  }

  testWidgets('more accounts need few queries more', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(4000, 3000);
    addTearDown(tester.view.reset);

    Future<({int open, int insert})> measure(int accounts) async {
      late int open, insert;

      await tester.runAsync(() async {
        await db.delete(db.transactions).go();
        await db.delete(db.accounts).go();
        await db.delete(db.exchangeRates).go();
        await seed(5);
        for (var i = 1; i < accounts; i++) {
          await addAccount('$i', currency: i.isEven ? 'USD' : 'VES');
        }

        final counter = _SelectCounter();
        Future<void> run(Future<void> Function() action) =>
            db.runWithInterceptor(() async {
              await action();
              for (var i = 0; i < 30; i++) {
                await Future<void>.delayed(const Duration(milliseconds: 40));
                await tester.pump();
              }
            }, interceptor: counter);

        await run(() => tester.pumpWidget(wrapWithApp(const DashboardPage())));
        open = counter.take();
        await run(() async {
          await addTransaction('new', -5, account: 'usd');
          db.markTablesUpdated([db.accounts, db.transactions]);
        });
        insert = counter.take();
      });

      expect(find.text('usd'), findsOneWidget);
      await unmount(tester);

      return (open: open, insert: insert);
    }

    final few = await measure(2);
    final many = await measure(12);
    debugPrint('Queries with 2 accounts: $few, with 12: $many');

    expect((many.open - few.open) / 10, lessThan(10));
    expect((many.insert - few.insert) / 10, lessThan(10));
  });

  testWidgets('the cards of the accounts never show a balance of zero before '
      'the real one, nor repeat their queries', (tester) async {
    await tester.runAsync(() async {
      await addAccount('usd', iniValue: 100);
      await addAccount('ves', currency: 'VES', iniValue: 48500);
    });

    late StateSetter rebuild;
    final amounts = <double>{};
    void readAmounts() => amounts.addAll(
      tester
          .widgetList<CurrencyDisplayer>(find.byType(CurrencyDisplayer))
          .map((widget) => widget.amountToConvert),
    );
    await tester.pumpWidget(
      wrapWithApp(
        StatefulBuilder(
          builder: (context, setState) {
            rebuild = setState;
            return HorizontalScrollableAccountList(
              dateRangeService: const DatePeriodState(),
              visibleAccountIds: const ['usd', 'ves'],
            );
          },
        ),
      ),
    );
    for (var i = 0; i < 12; i++) {
      readAmounts();
      await settle(tester, 1);
    }
    final balances = tester
        .widgetList<StreamBuilder<double>>(find.byType(StreamBuilder<double>))
        .map((widget) => widget.stream)
        .toList();
    rebuild(() {});
    await tester.pump();
    final rebuilt = tester
        .widgetList<StreamBuilder<double>>(find.byType(StreamBuilder<double>))
        .map((widget) => widget.stream)
        .toList();
    readAmounts();
    await unmount(tester);

    expect(amounts, {100, 48500});
    expect(balances, isNotEmpty);
    expect(rebuilt, balances);
  });
}
