import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/chat/widgets/voice_action_buttons.dart';
import 'package:nitido/app/transactions/form/transaction_form.page.dart';
import 'package:nitido/app/transactions/voice_input/voice_review_sheet.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/services/ai/tools/ai_tool.dart';
import 'package:nitido/core/services/ai/tools/impl/create_transaction_tool.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../../../support/app_database.dart';
import '../../../support/app_pages.dart';

void main() {
  useAppDatabase();

  setUp(() async {
    HiddenModeService.instance.unlockWithBiometric();
    await addAccount('bank', currency: 'VES', iniValue: 100000);
  });

  Future<void> openSheet(WidgetTester tester, String? currency) async {
    final result = await real(
      tester,
      () => CreateTransactionTool().execute({
        'amount': 10,
        'type': 'expense',
        'currency': ?currency,
        'categoryId': 'category',
        'title': 'fuel',
      }),
    );
    final proposal = (result as AiToolResultProposal).proposal;
    expect((proposal.accountId, proposal.currencyId), ('bank', currency ?? ''));

    final context = await pumpApp(tester, textScale: 0.5);
    unawaited(showVoiceReviewSheet(context, proposal: proposal));
    await settle(tester, 25);
  }

  Future<void> save(WidgetTester tester) async {
    tester
        .widget<VoiceActionButtons>(find.byType(VoiceActionButtons))
        .onSend!();
    await settle(tester);
  }

  Future<List<TransactionInDB>> saved(WidgetTester tester) =>
      real(tester, () => db.select(db.transactions).get());

  testWidgets('10 dollars in an account in bolivars are saved converted, as '
      'the sheet says', (tester) async {
    await real(tester, () => addRate(400));
    await openSheet(tester, 'USD');
    expect(find.textContaining('4,000 VES will be saved'), findsOneWidget);

    // Not on its own: the user has to see it
    await tester.pump(const Duration(seconds: 21));
    await settle(tester);
    expect(await saved(tester), isEmpty);

    await save(tester);
    final transaction = (await saved(tester)).single;
    expect(transaction.accountID, 'bank');
    expect(transaction.value, -4000);
    await closeApp(tester);
  });

  testWidgets('without a rate nothing is saved, and it says it', (
    tester,
  ) async {
    await openSheet(tester, 'USD');
    expect(find.textContaining('there is no rate'), findsOneWidget);

    await save(tester);

    expect(await saved(tester), isEmpty);
    expect(find.byType(VoiceActionButtons), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('the form gets the amount in the currency of the account', (
    tester,
  ) async {
    await real(tester, () => addRate(400));
    await openSheet(tester, 'USD');

    await tester.tap(find.text(t.nitido_ai.voice_review_edit_more));
    await settle(tester, 25);

    final prefill = tester
        .widget<TransactionFormPage>(find.byType(TransactionFormPage))
        .voicePrefill!;
    expect((prefill.amount, prefill.currencyId), (4000, 'VES'));
    await closeApp(tester);
  });

  for (final currency in ['VES', null]) {
    testWidgets('with "$currency", in an account in bolivars, it is saved on '
        'its own', (tester) async {
      await openSheet(tester, currency);
      expect(await saved(tester), isEmpty);

      await tester.pump(const Duration(seconds: 21));
      await settle(tester);

      expect((await saved(tester)).single.value, -10);
      await closeApp(tester);
    });
  }

  Future<void> chooseAccount(
    WidgetTester tester,
    String id, {
    String from = 'bank',
  }) async {
    await tester.tap(find.text(from));
    await settle(tester, 25);
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is RadioListTile<String> && w.value == id,
      ),
    );
    await settle(tester, 25);
  }

  testWidgets('10 dollars are still dollars in other account', (tester) async {
    await real(tester, () async {
      await addRate(400);
      await addAccount('other', currency: 'VES');
    });
    await openSheet(tester, 'USD');
    await chooseAccount(tester, 'other');
    expect(find.textContaining('4,000 VES will be saved'), findsOneWidget);

    await save(tester);

    final transaction = (await saved(tester)).single;
    expect((transaction.accountID, transaction.value), ('other', -4000));
    await closeApp(tester);
  });

  testWidgets('without a rate, only an account in dollars can have them', (
    tester,
  ) async {
    await openSheet(tester, 'USD');
    // The tool would have chosen it
    await real(tester, () async {
      await addAccount('other', currency: 'VES');
      await addAccount('dollars');
    });
    await chooseAccount(tester, 'other');
    await save(tester);
    expect(await saved(tester), isEmpty);

    await chooseAccount(tester, 'dollars', from: 'other');
    await save(tester);
    final transaction = (await saved(tester)).single;
    expect((transaction.accountID, transaction.value), ('dollars', -10));
    await closeApp(tester);
  });

  testWidgets('without a said currency, it is the one of the chosen account', (
    tester,
  ) async {
    await real(tester, () => addAccount('dollars'));
    await openSheet(tester, null);
    await chooseAccount(tester, 'dollars');
    await save(tester);

    final transaction = (await saved(tester)).single;
    expect((transaction.accountID, transaction.value), ('dollars', -10));
    await closeApp(tester);
  });
}
