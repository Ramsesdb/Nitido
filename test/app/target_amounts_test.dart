import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/budgets/budget_form_page.dart';
import 'package:nitido/app/goals/goal_form_page.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/budget/budget_service.dart';
import 'package:nitido/core/database/services/goal/goal_service.dart';
import 'package:nitido/core/models/goal/goal.dart';
import 'package:nitido/core/models/goal/goal_type.enum.dart';

import '../support/app_pages_widgets.dart';
import '../support/widgets.dart' show useAppDatabaseInWidgets;

/// Goals and budgets read what is typed like the rest of the app.
void main() {
  useAppDatabaseInWidgets();

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.byType(FilledButton).last);
    await settle(tester);
  }

  testWidgets('a goal amount typed with thousands', (tester) async {
    await pumpApp(tester, const GoalFormPage());
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'typed');
    await tester.enterText(fields.at(1), '1.500');
    await tester.enterText(fields.at(2), '2.000');
    await save(tester);
    final goals = await real(
      tester,
      () => GoalService.instance.getGoals().first,
    );
    await closeApp(tester);

    final goal = goals.singleWhere((g) => g.name == 'typed');
    expect((goal.amount, goal.initialAmount), (1500, 2000));
  });

  testWidgets('a budget amount typed with thousands', (tester) async {
    await pumpApp(tester, const BudgetFormPage(prevPage: SizedBox()));
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'typed');
    await tester.enterText(fields.at(1), '1.500');
    await save(tester);
    final budgets = await real(
      tester,
      () => BudgetServive.instance.getBudgets().first,
    );
    await closeApp(tester);

    expect(budgets.single.limitAmount, 1500);
  });

  testWidgets('editing does not read a saved decimal as thousands', (
    tester,
  ) async {
    // Older versions saved what was typed with any number of decimals
    final goal = Goal(
      id: 'edited',
      name: 'edited',
      amount: 100.125,
      initialAmount: 0,
      startDate: DateTime(2026),
      type: GoalType.income,
      trFilters: const TransactionFilterSetInDB(id: 'edited-filter'),
    );
    await real(tester, () => GoalService.instance.insertGoal(goal));
    await pumpApp(tester, GoalFormPage(goalToEdit: goal));
    await save(tester);
    final saved = await real(
      tester,
      () => GoalService.instance.getGoals().first,
    );
    await closeApp(tester);

    expect(
      saved.singleWhere((g) => g.id == 'edited').amount,
      closeTo(100.125, 0.01),
    );
  });
}
