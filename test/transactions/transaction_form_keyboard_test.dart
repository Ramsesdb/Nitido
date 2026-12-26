import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/transactions/form/transaction_form.page.dart';
import 'package:nitido/app/transactions/form/widgets/transaction_form_fields.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';

import '../auto_import/support/fake_listener.dart';
import '../support/app_database.dart';
import '../support/widgets.dart';

void main() {
  useAppDatabaseInWidgets();

  testWidgets('the field being typed stays visible on a small screen with the '
      'keyboard open', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    addTearDown(tester.view.reset);
    FakeListener();

    await tester.runAsync(() async {
      await addAccount('cash');
      await addTransaction('t', -20, account: 'cash');
    });
    final transaction = await tester.runAsync(
      () => TransactionService.instance.getTransactionById('t').first,
    );

    await tester.pumpWidget(
      wrapWithApp(
        TransactionFormPage(transactionToEdit: transaction),
        textScale: 1.3,
      ),
    );
    await settle(tester);

    for (final field in [
      find.byType(TransactionTitleField),
      find.byType(TransactionDescriptionField),
    ]) {
      final input = find.descendant(
        of: field,
        matching: find.byType(EditableText),
      );
      await tester.ensureVisible(input);
      await tester.showKeyboard(input);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await settle(tester);

      // An overflow of the page fails the test by itself
      final area = tester.getRect(
        find
            .ancestor(of: field, matching: find.byType(SingleChildScrollView))
            .first,
      );
      final visible = tester.getRect(input).intersect(area);
      expect(visible.height, greaterThan(20));

      tester.view.resetViewInsets();
      await settle(tester);
    }

    await unmount(tester);
  });
}
