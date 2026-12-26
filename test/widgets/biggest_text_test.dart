import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/budgets/budget_form_page.dart';
import 'package:nitido/app/budgets/budgets_page.dart';
import 'package:nitido/app/layout/widgets/app_bottom_bar.dart';
import 'package:nitido/app/transactions/auto_import/widgets/pending_import_tile.dart';
import 'package:nitido/app/transactions/widgets/transaction_list_tile.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/goal/goal_service.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/models/goal/goal_type.enum.dart';
import 'package:nitido/core/presentation/widgets/targets/target_status_card.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/core/routes/destinations.dart';

import '../support/app_database.dart';
import '../support/widgets.dart';

/// The biggest text of Android, on a narrow phone. A part that does not fit is
/// an error of the test.
void main() {
  useAppDatabaseInWidgets();

  const account = 'Banco Nacional de Prueba';

  Future<void> show(
    WidgetTester tester,
    Widget child, {
    double width = 360,
  }) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(wrapWithApp(child, textScale: 2));
    await settle(tester);
  }

  testWidgets('a transaction keeps its account and its whole date', (
    tester,
  ) async {
    final transaction = await tester.runAsync(() async {
      await addAccount(account);
      await addTransaction('t', -10, account: account, date: DateTime(2024));
      return TransactionService.instance.getTransactionById('t').first;
    });

    await show(
      tester,
      TransactionListTile(transaction: transaction!, heroTag: null),
    );
    expect(textOf(tester), contains(account));
    expect(textOf(tester), contains('2024'));
    await unmount(tester);

    // Where the date does not even fit alone, as in the form of a debt
    await show(
      tester,
      TransactionListTile(
        transaction: transaction,
        showAccount: false,
        heroTag: null,
      ),
      width: 240,
    );
    expect(textOf(tester), contains('2024'));
    await unmount(tester);
  });

  testWidgets('the bottom bar fits, with its names whole', (tester) async {
    await show(
      tester,
      const AppBottomBar(
        selectedDestination: AppMenuDestinationsID.transactions,
      ),
      width: 320,
    );

    final name = tester.renderObject<RenderParagraph>(
      find.text('Transacciones'),
    );
    expect(name.didExceedMaxLines, isFalse);
    await unmount(tester);
  });

  testWidgets('a possible duplicate keeps room for its amount', (tester) async {
    await show(
      tester,
      PendingImportTile(
        pendingImport: PendingImportInDB(
          id: 'p',
          amount: 1234.56,
          currencyId: 'VES',
          date: DateTime(2024),
          type: 'E',
          counterpartyName: 'Comercio de Prueba',
          rawText: 'text',
          channel: 'sms',
          confidence: 1,
          status: 'duplicate',
          createdAt: DateTime(2024),
        ),
      ),
      width: 320,
    );

    expect(tester.getSize(find.textContaining('Bs.')).width, greaterThan(180));
    final status = tester.renderObject<RenderParagraph>(
      find.text('Posible duplicado'),
    );
    expect(
      status.size.width,
      greaterThan(status.getMaxIntrinsicWidth(double.infinity) - 1),
    );
    await unmount(tester);
  });

  testWidgets('the two dates of a goal fit', (tester) async {
    final goal = await tester.runAsync(() async {
      await db
          .into(db.transactionFilterSets)
          .insertOnConflictUpdate(
            const TransactionFilterSet().toDBModel(id: 'f'),
          );
      await db
          .into(db.goals)
          .insertOnConflictUpdate(
            GoalInDB(
              id: 'goal',
              name: 'goal',
              amount: 100,
              initialAmount: 0,
              startDate: DateTime(2023, 9, 27),
              endDate: DateTime(2024, 9, 26),
              type: GoalType.income,
              filterID: 'f',
            ),
          );
      return GoalService.instance.getGoalById('goal').first;
    });

    await show(
      tester,
      SingleChildScrollView(
        child: FinancialTargetStatusCard(target: goal!, currentValue: 10),
      ),
    );
    expect(textOf(tester), contains('2023'));
    await unmount(tester);
  });

  testWidgets('the periodicity of a budget fits', (tester) async {
    await show(tester, const BudgetFormPage(prevPage: BudgetsPage()));
    await unmount(tester);
  });
}
