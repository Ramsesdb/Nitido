import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/accounts/details/account_details.dart';
import 'package:nitido/app/categories/form/category_form_functions.dart';
import 'package:nitido/app/transactions/recurrent_transactions_page.dart';
import 'package:nitido/app/transactions/widgets/transaction_list_date_separator.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/models/budget/budget.dart';
import 'package:nitido/core/models/date-utils/periodicity.dart';
import 'package:nitido/core/presentation/widgets/animated_progress_bar.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/presentation/widgets/targets/target_status_card.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../support/app_database.dart';
import '../support/stats_widgets.dart';

/// While the database is read no figure is shown: a zero, or an amount of
/// another day, would look like real data.
void main() {
  useAppDatabase();

  final now = DateTime.now();
  DateTime daysAgo(int days) =>
      DateTime(now.year, now.month, now.day - days, 12);

  List<double> amounts(WidgetTester tester) => [
    for (final amount in tester.widgetList<CurrencyDisplayer>(
      find.byType(CurrencyDisplayer),
    ))
      amount.amountToConvert,
  ];

  testWidgets('the balance of an account', (tester) async {
    await tester.runAsync(() => addAccount('a', iniValue: 100));
    final account = await tester.runAsync(
      () => AccountService.instance.getAccountById('a').first,
    );

    await tester.pumpWidget(
      testApp(AccountDetailsPage(account: account!, accountIconHeroTag: null)),
    );
    expect(amounts(tester), isNot(contains(0.0)));

    await settleDatabase(tester);
    expect(amounts(tester), contains(100.0));
    await unmount(tester);
  });

  testWidgets('the total of each day', (tester) async {
    await tester.runAsync(() async {
      await addAccount('a');
      await addTransaction('e', -7, account: 'a', date: daysAgo(1));
      await addTransaction('f', -3, account: 'a', date: daysAgo(2));
    });
    Widget day(int ago) => testApp(
      Scaffold(
        body: TransactionListDateSeparator(
          filters: const TransactionFilterSet(),
          date: daysAgo(ago),
        ),
      ),
    );

    await tester.pumpWidget(day(1));
    expect(amounts(tester), isEmpty);
    await settleDatabase(tester);
    expect(amounts(tester), [-7]);

    // The list reuses the row for another day
    await tester.pumpWidget(day(2));
    expect(amounts(tester), isEmpty);
    await settleDatabase(tester);
    expect(amounts(tester), [-3]);
    await unmount(tester);
  });

  testWidgets('the transactions that deleting a category would delete', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await addAccount('a');
      await addTransaction('e', -7, account: 'a');
    });
    await tester.pumpWidget(testApp(const Scaffold(body: SizedBox())));

    CategoryFormFunctions.deleteCategory(
      tester.element(find.byType(SizedBox).first),
      'category',
    );
    await tester.pump();
    expect(find.textContaining('(0)', findRichText: true), findsNothing);

    await settleDatabase(tester);
    expect(find.textContaining('(1)', findRichText: true), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('the recurrences and their total', (tester) async {
    await tester.runAsync(() async {
      await addAccount('a');
      await addTransaction(
        'r',
        -12,
        account: 'a',
        date: daysAgo(-3),
        repeatEach: Periodicity.month,
      );
    });
    await tester.pumpWidget(testApp(const RecurrentTransactionPage()));
    expect(find.textContaining('0 Transactions'), findsNothing);
    expect(amounts(tester), isEmpty);

    await settleDatabase(tester);
    expect(find.text('1 Transaction'), findsOneWidget);
    expect(amounts(tester), contains(-12.0));
    await unmount(tester);
  });

  testWidgets('what is left of a budget, without its current value', (
    tester,
  ) async {
    final budget = Budget(
      id: 'budget',
      name: 'budget',
      limitAmount: 500,
      startDate: daysAgo(9),
      endDate: daysAgo(-9),
      trFilters: const TransactionFilterSetInDB(id: 'filter'),
    );
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: SingleChildScrollView(
            child: FinancialTargetStatusCard(
              target: budget,
              currentValue: null,
            ),
          ),
        ),
      ),
    );
    // No percentage before reading the movements
    expect(
      tester
          .widget<AnimatedProgressBar>(find.byType(AnimatedProgressBar))
          .value,
      isNull,
    );

    await settleDatabase(tester);
    expect(
      tester
          .widget<Skeletonizer>(
            find.byWidgetPredicate((widget) => widget is Skeletonizer),
          )
          .enabled,
      isTrue,
    );
    await unmount(tester);
  });
}
