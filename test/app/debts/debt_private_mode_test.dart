import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/debts/components/debt_list.dart';
import 'package:nitido/app/debts/debt_details_page.dart';
import 'package:nitido/app/debts/debt_form_page.dart';
import 'package:nitido/app/debts/debts_page.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/debts/debt_service.dart';
import 'package:nitido/core/database/services/user-setting/private_mode_service.dart';
import 'package:nitido/core/models/debt/debt.dart';
import 'package:nitido/core/models/debt/debt_direction.enum.dart';

import '../../support/app_database.dart';
import '../../support/widgets.dart';

/// Every text on screen that shows [digits] is blurred.
void expectBlurred(String digits) {
  final shown = find.textContaining(digits, findRichText: true);
  expect(shown, findsWidgets);

  for (final element in shown.evaluate()) {
    final blur = element.findAncestorWidgetOfExactType<ImageFiltered>();
    expect(blur?.enabled, isTrue, reason: 'Not blurred: $digits');
  }
}

void main() {
  useAppDatabaseInWidgets();

  /// A loan of 600, with 250 already paid back, so 350 are left in 10 days
  Future<void> addLoan() async {
    await addAccount('a');
    await db
        .into(db.debts)
        .insert(
          DebtInDB(
            id: 'loan',
            name: 'loan',
            type: DebtDirection.lent,
            iconId: 'wallet',
            currencyId: 'USD',
            initialAmount: 600,
            startDate: DateTime(2020),
            endDate: DateUtils.dateOnly(
              DateTime.now().add(const Duration(days: 10)),
            ),
          ),
        );
    await addTransaction('payment', 250, account: 'a', debtId: 'loan');
    await PrivateModeService.instance.setPrivateMode(true);
  }

  tearDown(() => PrivateModeService.instance.setPrivateMode(false));

  Future<Debt> theLoan(WidgetTester tester) async => (await tester.runAsync(
    () => DebtService.instance.getDebtById('loan').first,
  ))!;

  testWidgets('private mode hides every amount of the debts', (tester) async {
    await tester.runAsync(addLoan);
    await tester.pumpWidget(wrapWithApp(const DebtsPage()));
    await settle(tester);

    // What is left, in the list
    expectBlurred('350');
    await unmount(tester);

    final debt = await theLoan(tester);
    await tester.pumpWidget(
      wrapWithApp(DebtDetailsPage(debtInitialData: debt)),
    );
    await settle(tester);

    // Paid back, total, left, and what is left per day
    for (final digits in ['250', '600', '350', '35.00']) {
      expectBlurred(digits);
    }
    await unmount(tester);
  });

  testWidgets('private mode hides the total of the debt form', (tester) async {
    await tester.runAsync(() async {
      await addLoan();
      // Lent some more, so the total is not the amount of the field
      await addTransaction('more', -100, account: 'a', debtId: 'loan');
    });

    await tester.pumpWidget(
      wrapWithApp(DebtFormPage(debt: await theLoan(tester))),
    );
    await settle(tester);

    expectBlurred('700');
    await unmount(tester);
  });

  testWidgets('no amount of a debt is shown before it is known', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await addLoan();
      await addTransaction('more', -100, account: 'a', debtId: 'loan');
      await PrivateModeService.instance.setPrivateMode(false);
    });
    final debt = await theLoan(tester);

    Finder amount(String digits) =>
        find.textContaining(digits, findRichText: true);

    // What is left in the list: not the initial 600 while it is loading
    await tester.pumpWidget(wrapWithApp(DebtList(debts: [debt])));
    expect(amount('600'), findsNothing);
    await settle(tester);
    expect(amount('450'), findsWidgets);
    await unmount(tester);

    // The card of the details: not «600 of 600 collected» while it is loading
    await tester.pumpWidget(
      wrapWithApp(DebtDetailsPage(debtInitialData: debt)),
    );
    expect(amount('600'), findsNothing);
    await settle(tester);
    expect(amount('700'), findsWidgets);
    await unmount(tester);

    // The total of the form: not without the movements
    await tester.pumpWidget(wrapWithApp(DebtFormPage(debt: debt)));
    expect(amount(' = '), findsNothing);
    await settle(tester);
    expect(amount('700'), findsWidgets);
    await unmount(tester);
  });

  testWidgets('a debt never shows the amount of another one', (tester) async {
    await tester.runAsync(() async {
      await addLoan();
      await db
          .into(db.debts)
          .insert(
            DebtInDB(
              id: 'other',
              name: 'other',
              type: DebtDirection.lent,
              iconId: 'wallet',
              currencyId: 'USD',
              initialAmount: 80,
              startDate: DateTime(2020),
            ),
          );
      await PrivateModeService.instance.setPrivateMode(false);
    });
    final loan = await theLoan(tester);
    final other = (await tester.runAsync(
      () => DebtService.instance.getDebtById('other').first,
    ))!;

    await tester.pumpWidget(wrapWithApp(DebtList(debts: [loan, other])));
    await settle(tester);

    // The first one is gone, as when it is closed
    await tester.pumpWidget(wrapWithApp(DebtList(debts: [other])));
    expect(find.textContaining('350', findRichText: true), findsNothing);
    await settle(tester);
    expect(find.textContaining('80', findRichText: true), findsWidgets);
    await unmount(tester);
  });
}
