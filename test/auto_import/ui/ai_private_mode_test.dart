import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/transactions/auto_import/ai_paste/ai_paste_result.dart';
import 'package:nitido/app/transactions/auto_import/ai_paste/ai_share.page.dart';
import 'package:nitido/app/transactions/auto_import/pending_imports.page.dart';
import 'package:nitido/core/database/services/user-setting/private_mode_service.dart';
import 'package:nitido/core/services/auto_import/ai_mailbox/ai_mailbox.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_catalog.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_paste_import.dart';

import '../../support/app_database.dart';
import '../support/fake_mailbox.dart';
import '../support/review_app.dart';

void main() {
  useReviewApp();

  final mailbox = AiMailbox.instance;
  late FakeMailbox server;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    server = FakeMailbox();
    mailbox.httpClient = server.client;
    await addAccount('Efectivo', iniValue: 1234.5);
    await PrivateModeService.instance.setPrivateMode(true);
  });

  tearDown(mailbox.dispose);
  tearDown(() => PrivateModeService.instance.setPrivateMode(false));

  /// Waits until [amount] is on screen, and checks that it is blurred.
  Future<void> expectHidden(WidgetTester tester, String amount) async {
    final shown = find.textContaining(amount);
    for (var i = 0; i < 300 && shown.evaluate().isEmpty; i++) {
      await settle(tester, 1);
    }
    // The blur learns that the mode is on after its first frame
    await settle(tester, 4);
    expect(shown, findsWidgets);
    for (final element in shown.evaluate()) {
      final blur = element.findAncestorWidgetOfExactType<ImageFiltered>();
      expect(blur?.enabled, isTrue, reason: 'Not blurred: ${element.widget}');
    }
  }

  testWidgets('private mode hides the balances of the summary', (tester) async {
    await openPages(tester, [const AiSharePage(isSummary: true)]);

    await expectHidden(tester, '1234.50');
    await closeApp(tester);
  });

  testWidgets('private mode hides what could not be added to the inbox', (
    tester,
  ) async {
    await onDb(tester, () async {
      await mailbox.setUp();
      final config = mailbox.state.value.config!;
      server
        ..appKey = config.appKey
        ..aiKey = config.aiKey;
      await mailbox.connect('https://mailbox.test');
    });
    server.propose([
      {
        'tipo': 'gasto',
        'importe': 4567.89,
        'moneda': 'XYZ',
        'fecha': '2026-01-05',
        'concepto': 'Panaderia Uno',
      },
    ]);
    await openPages(tester, [const PendingImportsPage()]);
    await tester.tap(find.byIcon(Icons.refresh));

    await expectHidden(tester, '4567.89');
    await closeApp(tester);
  });

  testWidgets('private mode hides what a pasted block could not add', (
    tester,
  ) async {
    await openPages(tester, [
      Scaffold(
        body: AiPasteIntro(
          result: AiPasteResult(
            found: 1,
            added: [],
            alreadyThere: 0,
            repeated: [],
            rejected: [
              AiRejectedRow(
                AiRowError.currency,
                ref: 'ref',
                concept: 'Panaderia Uno',
                amount: 4567.89,
                currency: 'XYZ',
              ),
            ],
          ),
        ),
      ),
    ]);

    await expectHidden(tester, '4567.89');
    await closeApp(tester);
  });
}
