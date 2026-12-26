import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/budgets/components/budget_evolution_chart.dart';
import 'package:nitido/app/goals/goal_details_page.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/goal/goal_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/budget/budget.dart';
import 'package:nitido/core/models/goal/goal.dart';
import 'package:nitido/core/models/goal/goal_type.enum.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/presentation/widgets/targets/financial_target_card.dart';
import 'package:nitido/core/presentation/widgets/targets/target_status_card.dart';

import '../../support/app_database.dart';
import '../../support/hidden_mode.dart';
import '../../support/stats_widgets.dart';

void main() {
  useAppDatabase();

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  Budget budget(DateTime start, DateTime end) => Budget(
    id: 'budget',
    name: 'budget',
    limitAmount: 500,
    startDate: start,
    endDate: end,
    trFilters: const TransactionFilterSetInDB(id: 'filter'),
  );

  testWidgets('on the last day there is one day left, and it is blurred', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await addAccount('a');
      await addTransaction('e', -100, account: 'a', date: now);
    });
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: SingleChildScrollView(
            child: FinancialTargetStatusCard(
              target: budget(DateTime(now.year, now.month, now.day - 9), today),
              currentValue: 100,
            ),
          ),
        ),
      ),
    );
    await settleDatabase(tester);

    final text = find.textContaining('per day');
    expect(tester.widget<Text>(text).data, contains(r'$400 per day'));
    expect(tester.widget<Text>(text).data, contains('Days left: 1'));
    expect(
      find.ancestor(of: text, matching: find.byType(BlurBasedOnPrivateMode)),
      findsOneWidget,
    );
    await unmount(tester);
  });

  testWidgets('the days to start and since the end are calendar days', (
    tester,
  ) async {
    Future<void> expectTimeline(int start, int end, String text) async {
      await tester.pumpWidget(
        testApp(
          Scaffold(
            body: FinancialTargetTimelineCard(
              target: budget(
                DateTime(now.year, now.month, now.day + start),
                DateTime(now.year, now.month, now.day + end),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text(text), findsOneWidget);
    }

    // Tomorrow is one day away, at any hour of today
    await expectTimeline(1, 10, '1 day to start');
    await expectTimeline(2, 10, '2 days to start');
    await expectTimeline(-10, -1, '1 day since expiration');
    await expectTimeline(-10, -3, '3 days since expiration');
    await unmount(tester);
  });

  testWidgets('the chart of a budget works with a single day', (tester) async {
    await tester.runAsync(() async {
      await addAccount('a');
      await addTransaction(
        'e',
        -100,
        account: 'a',
        date: DateTime(2026, 5, 10, 18),
      );
    });
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: BudgetEvolutionChart(
            budget: budget(DateTime(2026, 5, 10, 10), DateTime(2026, 5, 10)),
          ),
        ),
      ),
    );
    await settleDatabase(tester);
    final chart = tester.widget<LineChart>(find.byType(LineChart));
    await unmount(tester);

    expect(chart.data.lineBarsData.single.spots.map((e) => e.y), [0, 100]);
  });

  testWidgets('an open goal disappears when the Hidden Mode is locked', (
    tester,
  ) async {
    final goal = Goal(
      id: 'goal',
      name: 'goal',
      amount: 1000,
      initialAmount: 0,
      startDate: DateTime(2025),
      type: GoalType.income,
      trFilters: const TransactionFilterSetInDB(
        id: 'goal-filter',
        accountsIDs: ['savings'],
      ),
    );
    await tester.runAsync(() async {
      await addAccount('a');
      await addAccount('savings', type: AccountType.saving);
      await addTransaction('t', 300, account: 'a', to: 'savings');
      await GoalService.instance.insertGoal(goal);
      await enableHiddenMode();
    });
    HiddenModeService.instance.unlockWithBiometric();
    tester.view.physicalSize = const Size(2000, 4000);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(testApp(GoalDetailsPage(goal: goal)));
    await settleDatabase(tester);
    expect(find.byType(TargetHeader), findsOneWidget);
    expect(
      tester
          .widgetList<CurrencyDisplayer>(find.byType(CurrencyDisplayer))
          .first
          .amountToConvert,
      300,
    );

    HiddenModeService.instance.lock();
    await settleDatabase(tester);
    expect(find.byType(TargetHeader), findsNothing);
    expect(find.byType(CurrencyDisplayer), findsNothing);
    await unmount(tester);
  });
}
