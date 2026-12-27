import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/budgets/budget_form_page.dart';
import 'package:nitido/app/goals/goal_form_page.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/budget/budget_service.dart';
import 'package:nitido/core/database/services/goal/goal_service.dart';
import 'package:nitido/core/models/budget/budget.dart';
import 'package:nitido/core/models/date-utils/periodicity.dart';
import 'package:nitido/core/models/goal/goal.dart';
import 'package:nitido/core/models/goal/goal_type.enum.dart';

import '../support/app_database.dart' show setPreferences;
import '../support/app_pages_widgets.dart';
import '../support/widgets.dart' show useAppDatabaseInWidgets;

/// Goals and budgets read what is typed like the rest of the app.
void main() {
  useAppDatabaseInWidgets();

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.byType(FilledButton).last);
    await settle(tester);
  }

  Goal goalOf(String id, double amount, double initialAmount) => Goal(
    id: id,
    name: id,
    amount: amount,
    initialAmount: initialAmount,
    startDate: DateTime(2026),
    type: GoalType.income,
    trFilters: TransactionFilterSetInDB(id: '$id-filter'),
  );

  /// Saves the goal form of [goal] as it opens, and returns what was saved.
  Future<Goal> saveUntouched(WidgetTester tester, Goal goal) async {
    await real(tester, () => GoalService.instance.insertGoal(goal));
    await pumpApp(tester, GoalFormPage(goalToEdit: goal));
    await save(tester);
    final saved = await real(
      tester,
      () => GoalService.instance.getGoals().first,
    );
    await closeApp(tester);

    return saved.singleWhere((g) => g.id == goal.id);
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
    final saved = await saveUntouched(tester, goalOf('old', 100.125, 0));

    expect(saved.amount, 100.125);
  });

  testWidgets('a goal keeps the decimals of its currency', (tester) async {
    await real(tester, () => setPreferences(currency: 'BTC'));

    final saved = await saveUntouched(tester, goalOf('btc', 0.015, 0.004));

    expect((saved.amount, saved.initialAmount), (0.015, 0.004));
  });

  testWidgets('a budget keeps the decimals of its currency', (tester) async {
    await real(tester, () => setPreferences(currency: 'BTC'));
    final budget = Budget(
      id: 'btc-budget',
      name: 'btc',
      limitAmount: 0.015,
      intervalPeriod: Periodicity.month,
      trFilters: const TransactionFilterSetInDB(id: 'btc-budget-filter'),
    );
    await real(tester, () => BudgetServive.instance.insertBudget(budget));

    await pumpApp(
      tester,
      BudgetFormPage(budgetToEdit: budget, prevPage: const SizedBox()),
    );
    await save(tester);
    final budgets = await real(
      tester,
      () => BudgetServive.instance.getBudgets().first,
    );
    await closeApp(tester);

    expect(budgets.singleWhere((b) => b.id == budget.id).limitAmount, 0.015);
  });

  testWidgets('a KWD budget of a dinar and a quarter', (tester) async {
    await real(tester, () => setPreferences(currency: 'KWD'));
    await pumpApp(tester, const BudgetFormPage(prevPage: SizedBox()));
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'kwd');
    await tester.enterText(fields.at(1), '1.250');
    await save(tester);
    final budgets = await real(
      tester,
      () => BudgetServive.instance.getBudgets().first,
    );
    await closeApp(tester);

    expect(budgets.singleWhere((b) => b.name == 'kwd').limitAmount, 1.25);
  });
}
