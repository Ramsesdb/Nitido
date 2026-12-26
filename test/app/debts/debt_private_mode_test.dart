import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/debts/debt_details_page.dart';
import 'package:nitido/app/debts/debts_page.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/debts/debt_service.dart';
import 'package:nitido/core/database/services/user-setting/private_mode_service.dart';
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
            endDate: DateTime.now().add(const Duration(days: 10, hours: 12)),
          ),
        );
    await addTransaction('payment', 250, account: 'a', debtId: 'loan');
    await PrivateModeService.instance.setPrivateMode(true);
  }

  tearDown(() => PrivateModeService.instance.setPrivateMode(false));

  testWidgets('private mode hides every amount of the debts', (tester) async {
    await tester.runAsync(addLoan);
    await tester.pumpWidget(wrapWithApp(const DebtsPage()));
    await settle(tester);

    // What is left, in the list
    expectBlurred('350');
    await unmount(tester);

    final debt = (await tester.runAsync(
      () => DebtService.instance.getDebtById('loan').first,
    ))!;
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
}
