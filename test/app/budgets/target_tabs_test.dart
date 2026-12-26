import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/budgets/budget_details_page.dart';
import 'package:nitido/app/budgets/budgets_page.dart';
import 'package:nitido/app/goals/goal_details_page.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/budget/budget_service.dart';
import 'package:nitido/core/database/services/goal/goal_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/models/budget/budget.dart';
import 'package:nitido/core/models/date-utils/periodicity.dart';
import 'package:nitido/core/models/goal/goal.dart';
import 'package:nitido/core/models/goal/goal_type.enum.dart';
import 'package:nitido/core/presentation/widgets/targets/financial_target_card.dart';
import 'package:nitido/core/presentation/widgets/targets/target_status_card.dart';

import '../../support/app_database.dart';
import '../../support/hidden_mode.dart';
import '../../support/stats_widgets.dart';

void main() {
  useAppDatabase();
  setUpAll(listenVisibleAccounts);

  final budget = Budget(
    id: 'budget',
    name: 'budget',
    limitAmount: 500,
    intervalPeriod: Periodicity.month,
    trFilters: const TransactionFilterSetInDB(id: 'budget-filter'),
  );

  final goal = Goal(
    id: 'goal',
    name: 'goal',
    amount: 1000,
    initialAmount: 0,
    startDate: DateTime(2025),
    type: GoalType.income,
    trFilters: const TransactionFilterSetInDB(id: 'goal-filter'),
  );

  /// Opens the second tab of [page] and comes back to the first one, that has
  /// to show [content] with the changes made meanwhile.
  Future<void> goAndBack(
    WidgetTester tester,
    Widget page, {
    required Finder content,
    required Future<void> Function() change,
  }) async {
    tester.view.physicalSize = const Size(3000, 4000);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(testApp(page));
    await settleDatabase(tester);
    expect(content, findsOneWidget);

    await tester.tap(find.byType(Tab).at(1));
    await settleDatabase(tester);
    expect(content, findsNothing);
    await tester.runAsync(change);

    await tester.tap(find.byType(Tab).at(0));
    await settleDatabase(tester);
  }

  setUp(() async {
    HiddenModeService.instance.unlockWithBiometric();
    await db.delete(db.budgets).go();
    await db.delete(db.goals).go();
    await db.delete(db.transactionFilterSets).go();
    await addAccount('a');
    await addTransaction('t', 100, account: 'a');
  });

  testWidgets('the list of budgets survives a change of tab', (tester) async {
    await tester.runAsync(() => BudgetServive.instance.insertBudget(budget));
    await goAndBack(
      tester,
      const BudgetsPage(),
      content: find.byType(FinancialTargetCard),
      change: () => BudgetServive.instance.insertBudget(
        Budget(
          id: 'other',
          name: 'other',
          limitAmount: 10,
          intervalPeriod: Periodicity.month,
          trFilters: const TransactionFilterSetInDB(id: 'other-filter'),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(FinancialTargetCard), findsNWidgets(2));
    await unmount(tester);
  });

  testWidgets('the details of a budget survive a change of tab', (
    tester,
  ) async {
    await tester.runAsync(() => BudgetServive.instance.insertBudget(budget));
    await goAndBack(
      tester,
      BudgetDetailsPage(budget: budget),
      content: find.byType(FinancialTargetStatusCard),
      change: () => addTransaction('e', -130, account: 'a'),
    );

    expect(tester.takeException(), isNull);
    expect(
      tester
          .widget<FinancialTargetStatusCard>(
            find.byType(FinancialTargetStatusCard),
          )
          .currentValue,
      130,
    );
    await unmount(tester);
  });

  testWidgets('the details of a goal survive a change of tab', (tester) async {
    await tester.runAsync(() => GoalService.instance.insertGoal(goal));
    await goAndBack(
      tester,
      GoalDetailsPage(goal: goal),
      content: find.byType(FinancialTargetStatusCard),
      change: () => addTransaction('more', 50, account: 'a'),
    );

    expect(tester.takeException(), isNull);
    expect(
      tester
          .widget<FinancialTargetStatusCard>(
            find.byType(FinancialTargetStatusCard),
          )
          .currentValue,
      150,
    );
    await unmount(tester);
  });
}
