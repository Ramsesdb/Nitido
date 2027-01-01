import 'package:collection/collection.dart';
import 'package:drift/drift.dart' show QueryExecutor, QueryInterceptor;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/stats/stats_page.dart';
import 'package:nitido/app/stats/widgets/balance_bar_chart.dart';
import 'package:nitido/app/stats/widgets/fund_evolution_info.dart';
import 'package:nitido/app/stats/widgets/income_by_source/income_breakdown_table.dart';
import 'package:nitido/app/stats/widgets/income_by_source/income_by_source_tab.dart';
import 'package:nitido/app/stats/widgets/movements_distribution/pie_chart_by_categories.dart';
import 'package:nitido/app/stats/widgets/movements_distribution/tags_stats.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/private_mode_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/date-utils/date_period.dart';
import 'package:nitido/core/models/date-utils/date_period_state.dart';
import 'package:nitido/core/models/date-utils/periodicity.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';

import '../../support/app_database.dart';
import '../../support/stats_widgets.dart';

class _SelectCounter extends QueryInterceptor {
  int selects = 0;

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    selects++;
    return executor.runSelect(statement, args);
  }
}

/// A custom range as the date picker saves it.
DatePeriodState range(DateTime first, DateTime last) => DatePeriodState(
  datePeriod: DatePeriod.customRange(
    first,
    DateTime(
      last.year,
      last.month,
      last.day + 1,
    ).subtract(const Duration(milliseconds: 1)),
  ),
);

const allTime = DatePeriodState(datePeriod: DatePeriod.allTime());

Future<void> tagTransaction(String id, List<String> tags) async {
  for (final tag in tags) {
    await db
        .into(db.tags)
        .insertOnConflictUpdate(
          TagInDB(id: tag, name: tag, color: '4385be', displayOrder: 1),
        );
    await db
        .into(db.transactionTags)
        .insert(TransactionTag(transactionID: id, tagID: tag));
  }
}

void main() {
  useAppDatabase();

  Future<void> show(WidgetTester tester, Widget chart) async {
    tester.view.physicalSize = const Size(1200, 5000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(testApp(Scaffold(body: chart)));
    await settleDatabase(tester);
  }

  List<BarChartGroupData> bars(WidgetTester tester) =>
      tester.widget<BarChart>(find.byType(BarChart)).data.barGroups;

  LineChartData line(WidgetTester tester) =>
      tester.widget<LineChart>(find.byType(LineChart)).data;

  List<double> amounts(WidgetTester tester, Type parent) => tester
      .widgetList<CurrencyDisplayer>(
        find.descendant(
          of: find.byType(parent),
          matching: find.byType(CurrencyDisplayer),
        ),
      )
      .map((e) => e.amountToConvert)
      .toList();

  Widget evolution(DatePeriodState period, {List<String>? accounts}) =>
      SingleChildScrollView(
        child: FundEvolutionInfo(
          dateRange: period,
          filters: TransactionFilterSet(accountsIDs: accounts),
        ),
      );

  group('income by source', () {
    Future<({double kpi, double bars, double table, int pie})> showTab(
      WidgetTester tester,
      DatePeriodState period,
    ) async {
      await show(
        tester,
        IncomeBySourceTab(
          filters: const TransactionFilterSet(),
          dateRangeService: period,
        ),
      );

      final shown = (
        kpi: amounts(tester, IncomeBySourceTab).first,
        bars: bars(tester).map((g) => g.barRods.first.toY).sum,
        table: amounts(tester, IncomeBreakdownTable).sum,
        pie: tester
            .widget<PieChart>(find.byType(PieChart))
            .data
            .sections
            .length,
      );
      await unmount(tester);

      return shown;
    }

    testWidgets('only counts what changes the balance', (tester) async {
      final date = DateTime(2025, 2, 5);
      await tester.runAsync(() async {
        await addAccount('a');
        await addTransaction('ok', 100, account: 'a', date: date);
        await addTransaction(
          'voided',
          500,
          account: 'a',
          date: date,
          status: TransactionStatus.voided,
        );
        await addTransaction(
          'pending',
          250,
          account: 'a',
          date: date,
          status: TransactionStatus.pending,
        );
        await addTransaction(
          'rule',
          70,
          account: 'a',
          date: date,
          repeatEach: Periodicity.month,
        );
      });

      for (final period in [
        range(DateTime(2025), DateTime(2025, 4, 30)),
        allTime,
      ]) {
        expect(await showTab(tester, period), (
          kpi: 100,
          bars: 100,
          table: 100,
          pie: 1,
        ));
      }
    });

    testWidgets('everything adds up with several tags or none', (tester) async {
      await tester.runAsync(() async {
        final date = DateTime(2025, 2, 5);
        await addAccount('a');
        await addTransaction('two', 100, account: 'a', date: date);
        await tagTransaction('two', ['T1', 'T2']);
        await addTransaction('none', 900, account: 'a', date: date);
      });

      expect(
        await showTab(tester, range(DateTime(2025), DateTime(2025, 4, 30))),
        (kpi: 1000, bars: 1000, table: 1000, pie: 3),
      );
    });

    testWidgets('the bars have the last day of the range', (tester) async {
      await tester.runAsync(() async {
        await addAccount('a');
        await addTransaction(
          'last',
          100,
          account: 'a',
          date: DateTime(2025, 12, 10, 12),
        );
      });

      for (final first in [9, 10]) {
        final shown = await showTab(
          tester,
          range(DateTime(2025, 12, first), DateTime(2025, 12, 10)),
        );
        expect(shown.bars, 100);
      }
    });

    testWidgets('touching the charts does not query again', (tester) async {
      await tester.runAsync(() async {
        await addAccount('a');
        for (var i = 0; i < 20; i++) {
          await addTransaction('t$i', 10, account: 'a');
        }
      });
      final counter = _SelectCounter();

      for (final chart in [
        const IncomeBySourceTab(
          filters: TransactionFilterSet(),
          dateRangeService: allTime,
        ),
        const PieChartByCategories(datePeriodState: allTime),
      ]) {
        await AppDB.instance.runWithInterceptor(() async {
          await show(tester, SingleChildScrollView(child: chart));
          counter.selects = 0;
          tester
              .widget<PieChart>(find.byType(PieChart))
              .data
              .pieTouchData
              .touchCallback!(
            const FlLongPressEnd(LongPressEndDetails()),
            null,
          );
          await settleDatabase(tester);
        }, interceptor: counter);
        await unmount(tester);
        expect(counter.selects, 0);
      }
    });
  });

  testWidgets('the tags ignore the voided transactions', (tester) async {
    await tester.runAsync(() async {
      await addAccount('a');
      await addTransaction('ok', 100, account: 'a');
      await addTransaction(
        'voided',
        500,
        account: 'a',
        status: TransactionStatus.voided,
      );
      await tagTransaction('ok', ['T1']);
      await tagTransaction('voided', ['T1']);
    });
    await show(tester, const TagStats(filters: TransactionFilterSet()));
    final shown = amounts(tester, TagStats);
    await unmount(tester);

    expect(shown, [100]);
  });

  testWidgets('the balance bars cover exactly the range', (tester) async {
    await tester.runAsync(() async {
      await addAccount('a');
      for (final (id, value, date) in [
        ('before', 7000.0, DateTime(2026, 3, 2)),
        ('march', 100.0, DateTime(2026, 3, 22)),
        ('april', 1000.0, DateTime(2026, 4, 10, 20)),
        ('after', 9000.0, DateTime(2026, 4, 20)),
        ('expense', -30.0, DateTime(2026, 4, 1)),
      ]) {
        await addTransaction(id, value, account: 'a', date: date);
      }
    });
    await show(
      tester,
      BalanceBarChart(
        dateRange: range(DateTime(2026, 3, 20), DateTime(2026, 4, 10)),
      ),
    );
    final groups = bars(tester);
    await unmount(tester);

    expect(groups.map((g) => g.barRods.first.toY), [100, 0, 0, 0, 1000]);
    expect(groups.map((g) => g.barRods.last.toY), [0, 0, 30, 0, 0]);
  });

  group('balance evolution', () {
    final tenDays = range(DateTime(2026, 3), DateTime(2026, 3, 10));

    testWidgets('only has the chosen accounts', (tester) async {
      await tester.runAsync(() async {
        await addAccount('a', iniValue: 1000);
        await addAccount('b', iniValue: 5000);
      });

      for (final (account, balance) in [('a', 1000), ('b', 5000)]) {
        await show(tester, evolution(tenDays, accounts: [account]));
        final values = line(tester).lineBarsData.single.spots.map((e) => e.y);
        expect(values.toSet(), {balance});
      }
      await unmount(tester);
    });

    testWidgets('does not have the savings while they are hidden', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await addAccount('a', iniValue: 1000);
        await addAccount('secret', type: AccountType.saving, iniValue: 5000);
      });
      expect(HiddenModeService.instance.isLocked, isTrue);

      await show(tester, StatsPage(initialIndex: 3, dateRangeService: tenDays));
      final values = line(tester).lineBarsData.single.spots.map((e) => e.y);
      await unmount(tester);

      expect(values.toSet(), {1000});
    });

    testWidgets('the dates of another year fit in the button of the period', (
      tester,
    ) async {
      final otherYear = range(DateTime(2099, 11, 20), DateTime(2099, 12, 30));

      await show(
        tester,
        StatsPage(initialIndex: 3, dateRangeService: otherYear),
      );
      expect(tester.takeException(), isNull);
      expect(find.textContaining('2099'), findsWidgets);
      await unmount(tester);
    });

    testWidgets('works with ranges under a day', (tester) async {
      await tester.runAsync(
        () => addAccount(
          'a',
          iniValue: 100,
          date: DateTime.now().subtract(const Duration(minutes: 1)),
        ),
      );

      for (final period in [
        allTime,
        range(DateTime(2099, 5, 10), DateTime(2099, 5, 10)),
      ]) {
        await show(tester, evolution(period));
        expect(line(tester).lineBarsData.single.spots, hasLength(2));
        expect(line(tester).lineBarsData.single.spots.last.y, 100);
      }
      await unmount(tester);
    });

    testWidgets('ends in the current balance and explains every point', (
      tester,
    ) async {
      final now = DateTime.now();
      await tester.runAsync(() async {
        await addAccount('a', iniValue: 1000, date: DateTime(now.year - 1));
        await addTransaction('today', -500, account: 'a', date: now);
      });
      await show(tester, evolution(allTime));

      List<LineTooltipItem?> tooltips() {
        final data = line(tester);
        final bar = data.lineBarsData.single;

        return data.lineTouchData.touchTooltipData.getTooltipItems([
          for (final spot in bar.spots) LineBarSpot(bar, 0, spot),
        ]);
      }

      expect(line(tester).lineBarsData.single.spots.last.y, 500);
      expect(tooltips(), everyElement(isNotNull));

      await tester.runAsync(
        () => PrivateModeService.instance.setPrivateMode(true),
      );
      await settleDatabase(tester, rounds: 5);
      expect(tooltips(), everyElement(isNull));

      await tester.runAsync(
        () => PrivateModeService.instance.setPrivateMode(false),
      );
      await unmount(tester);
    });

    testWidgets('needs few queries', (tester) async {
      await tester.runAsync(() async {
        await addAccount('a', iniValue: 1000);
        await addAccount('v', iniValue: 1000, currency: 'VES');
        await addRate(50, date: DateTime(2025));
        for (var i = 0; i < 60; i++) {
          await addTransaction(
            't$i',
            i.isEven ? 10 : -5,
            account: i % 3 == 0 ? 'v' : 'a',
            date: DateTime(2025, 1, 1 + i * 6),
          );
        }
      });
      final counter = _SelectCounter();
      final year = range(DateTime(2025), DateTime(2025, 12, 31));

      await AppDB.instance.runWithInterceptor(() async {
        await show(tester, evolution(year, accounts: ['a', 'v']));
        expect(line(tester).lineBarsData.single.spots.length, greaterThan(90));
        expect(counter.selects, lessThan(30));

        counter.selects = 0;
        // Other filters, but with the same content
        await show(tester, evolution(year, accounts: ['a', 'v']));
        expect(counter.selects, lessThan(10));
      }, interceptor: counter);
      await unmount(tester);
    });
  });
}
