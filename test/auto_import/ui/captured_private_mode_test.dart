import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/transactions/auto_import/pending_imports.page.dart';
import 'package:nitido/app/transactions/auto_import/proposal_review.page.dart';
import 'package:nitido/core/database/services/user-setting/private_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/services/auto_import/dedupe/fingerprint_registry.dart';

import '../../support/app_database.dart';
import '../support/catch_up.dart';
import '../support/review_app.dart';

const _bank = 'Banco de Venezuela';

void main() {
  useReviewApp();

  setUp(() async {
    await FingerprintRegistry.instance.clear();
    appStateSettings[SettingKey.nexusAiEnabled] = '0';
  });

  tearDown(() => PrivateModeService.instance.setPrivateMode(false));

  /// Every text on screen that shows [amount] is blurred, only the ones of the
  /// dialog when there is one.
  void expectBlurred(String amount) {
    final dialog = find.byType(AlertDialog);
    var shown = find.textContaining(amount, findRichText: true);
    if (dialog.evaluate().isNotEmpty) {
      shown = find.descendant(of: dialog, matching: shown);
    }
    expect(shown, findsWidgets, reason: amount);

    for (final element in shown.evaluate()) {
      final blur = element.findAncestorWidgetOfExactType<ImageFiltered>();
      expect(blur?.enabled, isTrue, reason: 'Not blurred: ${element.widget}');
    }
  }

  /// Planning takes several round trips to the database.
  Future<void> waitForDialog(WidgetTester tester) async {
    for (var i = 0; i < 200; i++) {
      if (find.byType(AlertDialog).evaluate().isNotEmpty) break;
      await settle(tester, 1);
    }
    await settle(tester, 4); // Until it stops moving
    expect(find.byType(AlertDialog), findsOneWidget);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await settle(tester);
  }

  testWidgets('private mode hides the amounts of the captured movements', (
    tester,
  ) async {
    await onDb(tester, () async {
      await addAccount('Binance', iniValue: 100);
      await addAccount(_bank, currency: 'VES');
      await addRate(500, date: DateTime(2020));
      for (final order in ['O1', 'O2']) {
        await captureP2pOrder(
          catchUpCapture(),
          order,
          at: DateTime.now().subtract(const Duration(minutes: 30)),
        );
      }
      await PrivateModeService.instance.setPrivateMode(true);
    });

    // The list of what there is to review
    await openPages(tester, [const PendingImportsPage()]);
    expectBlurred('10,00');
    expectBlurred('5.000,00');

    // The summary before saving several
    await tap(tester, find.byType(PopupMenuButton<void>));
    await tap(tester, find.text('Select several'));
    await tap(tester, find.byIcon(Icons.select_all));
    await tap(tester, find.text('Confirm'));
    await waitForDialog(tester);
    expectBlurred('20,00');
    await tap(tester, find.text('Cancel'));
    await closeApp(tester);

    // The proposal to unite with an order, and the question before doing it
    final money = await onDb(tester, () async {
      await captureBankIncome(
        catchUpCapture(),
        '111',
        at: DateTime.now().subtract(const Duration(minutes: 20)),
      );
      return (await proposals()).singleWhere((p) => p.type == 'I');
    });
    await openPages(tester, [ProposalReviewPage(pendingImport: money)]);
    expectBlurred('10,00');
    await tap(tester, find.text('Unite').first);
    await waitForDialog(tester);
    expectBlurred('10,00');
    await tap(tester, find.text('Cancel'));
    await closeApp(tester);
  });
}
