import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:nitido/app/transactions/auto_import/ai_paste/ai_share.page.dart';
import 'package:nitido/app/transactions/auto_import/pending_imports.page.dart';
import 'package:nitido/app/transactions/auto_import/proposal_review.page.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_block.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_choices.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_paste_import.dart';

import '../../support/app_database.dart';
import '../../support/hidden_mode.dart';
import '../support/catch_up.dart';
import '../support/review_app.dart';

String get yesterday => DateFormat(
  'yyyy-MM-dd',
).format(DateTime.now().subtract(const Duration(days: 1)));

String block(List<Map<String, Object?>> rows) =>
    'Listo:\n```json\n${jsonEncode({'v': 1, 'movimientos': rows})}\n```';

Map<String, Object?> expense(
  double amount, {
  String currency = 'USD',
  String? account = 'Efectivo',
}) => {
  'tipo': 'gasto',
  'importe': amount,
  'moneda': currency,
  'fecha': yesterday,
  'concepto': 'Panaderia Uno',
  'cuenta': account,
  'categoria': 'Comida',
};

/// The clipboard of the phone: what it has, what was copied to it as sensitive,
/// and how many times it was read.
class FakeClipboard {
  FakeClipboard(WidgetTester tester) {
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method != 'Clipboard.getData') return null;
      reads++;
      return {'text': text};
    });
    const sensitive = MethodChannel('com.nitido.app/clipboard');
    messenger.setMockMethodCallHandler(sensitive, (call) async {
      copied = call.arguments as String;
      return null;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
      messenger.setMockMethodCallHandler(sensitive, null);
    });
  }

  String text = '';
  String? copied;
  int reads = 0;
}

void main() {
  useReviewApp();

  setUp(() async {
    await addAccount('Efectivo', iniValue: 100);
    await addAccount('Banco de Venezuela', currency: 'VES', iniValue: 90000);
    await addCategory('Comida', type: CategoryType.E);
  });

  bool shows(String text) => find.textContaining(text).evaluate().isNotEmpty;

  /// The database is asked one thing after another: waits until [answer] is
  /// shown.
  Future<void> waitFor(WidgetTester tester, String answer) async {
    for (var i = 0; i < 300 && !shows(answer); i++) {
      await settle(tester, 1);
    }
    await settle(tester, 4);
  }

  /// Waits until what is shown can be copied, and returns what was.
  Future<String> copy(WidgetTester tester, FakeClipboard clipboard) async {
    bool isReady() => find
        .widgetWithText(FilledButton, 'Copy')
        .evaluate()
        .any((e) => (e.widget as FilledButton).enabled);
    for (var i = 0; i < 300 && !isReady(); i++) {
      await settle(tester, 1);
    }
    clipboard.copied = null;
    await tester.tap(find.widgetWithText(FilledButton, 'Copy'));
    await settle(tester);
    return clipboard.copied!;
  }

  Future<void> paste(WidgetTester tester, String answer) async {
    await tester.tap(find.text('Paste from AI'));
    await waitFor(tester, answer);
  }

  Future<void> uncheck(WidgetTester tester, String account) async {
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(Row, account),
        matching: find.byType(Checkbox),
      ),
    );
    await settle(tester);
  }

  Future<List<PendingImportInDB>> pasted(
    WidgetTester tester,
    List<Map<String, Object?>> rows,
  ) => onDb(tester, () async {
    final result = await AiPasteImport.instance.import(block(rows));
    return [for (final id in result.added) await proposalById(id)];
  });

  testWidgets('what is pasted is told, and saved only if the user says', (
    tester,
  ) async {
    final clipboard = FakeClipboard(tester)
      ..text = block([expense(5), expense(5), expense(-1)]);
    await openPages(tester, [const PendingImportsPage()]);
    final readsBefore = clipboard.reads;

    await paste(tester, 'movements found');
    final found = shows('3 movements found.');
    final rejected = shows('1 can not be added:');
    final why = shows('Panaderia Uno: invalid amount');
    final waiting = await transactions(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Save 2'));
    await waitFor(tester, '2 movements saved');
    final saved = await transactions(tester);

    await paste(tester, 'already been pasted');
    final again = shows('2 had already been pasted.');
    await tester.tap(find.text('Close'));
    await settle(tester);
    await closeApp(tester);

    expect((readsBefore, clipboard.reads), (0, 2));
    expect((found, rejected, why, again), (true, true, true, true));
    expect(waiting, isEmpty);
    expect(saved.map((t) => t.value), [-5, -5]);
  });

  testWidgets('another movement written like one there can be added', (
    tester,
  ) async {
    FakeClipboard(tester).text = block([expense(5)]);
    await openPages(tester, [const PendingImportsPage()]);
    await paste(tester, 'movement found');
    await tester.tap(find.widgetWithText(FilledButton, 'Save 1'));
    await waitFor(tester, '1 movement saved');

    await paste(tester, 'already been pasted');
    await tester.tap(find.text('They are other movements: add them'));
    await waitFor(tester, 'as a possible duplicate');
    final isTold = shows('1 is in To review, as a possible duplicate.');
    await tester.tap(find.text('Close'));
    await settle(tester);
    final rows = await onDb(tester, proposals);
    final saved = await transactions(tester);
    await closeApp(tester);

    // The user looks at it and saves it too
    await openPages(tester, [ProposalReviewPage(pendingImport: rows.last)]);
    await tester.tap(find.text('Confirmar y guardar'));
    await settle(tester);
    final savedThen = await transactions(tester);
    await closeApp(tester);

    expect(isTold, isTrue);
    expect(rows.map((p) => p.status), ['confirmed', 'duplicate']);
    expect(saved, hasLength(1));
    expect(savedThen.map((t) => t.value), [-5, -5]);
  });

  testWidgets('a block that is cut is told, and nothing is added', (
    tester,
  ) async {
    final text = block([expense(5), expense(6)]);
    FakeClipboard(tester).text = text.substring(0, text.length - 60);
    await openPages(tester, [const PendingImportsPage()]);

    await paste(tester, 'The block is cut');
    final isTold = shows('The block is cut');
    final rows = await onDb(tester, proposals);
    await closeApp(tester);

    expect(isTold, isTrue);
    expect(rows, isEmpty);
  });

  testWidgets('before the account was opened, it is not saved', (tester) async {
    final today = DateTime.now();
    await onDb(
      tester,
      () => addAccount(
        'Nueva',
        date: DateTime(today.year, today.month, today.day),
      ),
    );
    final pending = await onDb(tester, () async {
      final result = await AiPasteImport.instance.import(
        block([expense(5, account: 'Nueva')]),
      );
      return proposalById(result.added.single);
    });

    await openPages(tester, [ProposalReviewPage(pendingImport: pending)]);
    await tester.tap(find.text('Confirmar y guardar'));
    await settle(tester);
    final isTold = shows('Nueva was opened on');
    final saved = await transactions(tester);
    await closeApp(tester);

    expect(isTold, isTrue);
    expect(saved, isEmpty);
  });

  testWidgets('keeps what the AI said arrives of a transfer', (tester) async {
    Map<String, Object?> transfer(
      double sent,
      Object arrives, {
      String to = 'Zinli',
    }) => {
      ...expense(sent),
      'tipo': 'transferencia',
      'cuenta_destino': to,
      'importe_destino': arrives,
    };
    await onDb(tester, () => addAccount('Zinli'));
    final rows = await pasted(tester, [
      transfer(100, 97, to: 'Zinly'),
      transfer(50, 48),
      transfer(20, '19,50'),
    ]);

    Future<void> tap(String text) async {
      // The last one is the one of the sheet that is open
      await tester.tap(find.text(text).last);
      await settle(tester);
    }

    String arrives() => tester
        .widget<TextFormField>(
          find.widgetWithText(TextFormField, 'Monto recibido (neto)'),
        )
        .controller!
        .text;

    // It did not name an account that the app has
    await openPages(tester, [ProposalReviewPage(pendingImport: rows[0])]);
    await tap('Seleccionar cuenta destino');
    await tap('Zinli');
    final ofUnknown = arrives();
    await closeApp(tester);

    // It named one, and another is chosen: also after trying one in bolivars
    await openPages(tester, [ProposalReviewPage(pendingImport: rows[1])]);
    await tap('Zinli');
    await tap('Banco de Venezuela');
    await tap('Banco de Venezuela');
    await tap('Efectivo');
    final ofAnother = arrives();
    await closeApp(tester);

    // What can not be read is not the amount sent
    await openPages(tester, [ProposalReviewPage(pendingImport: rows[2])]);
    final ofUnreadable = arrives();
    await closeApp(tester);

    expect((ofUnknown, ofAnother, ofUnreadable), ('97.00', '48.00', ''));
  });

  testWidgets('tells why the account that the AI named is not chosen', (
    tester,
  ) async {
    final pending = await onDb(tester, () async {
      final result = await AiPasteImport.instance.import(
        block([expense(5, account: 'Banco de Venezuela')]),
      );
      return proposalById(result.added.single);
    });

    await openPages(tester, [ProposalReviewPage(pendingImport: pending)]);
    final isTold = shows(
      'The AI named Banco de Venezuela, which is in VES, but the amount is '
      'in USD.',
    );
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await settle(tester);
    await tester.tap(find.text('VES').last);
    await settle(tester);
    // What was told in dollars is not the same number in bolivars
    final amount = tester
        .widget<TextFormField>(find.widgetWithText(TextFormField, 'Monto'))
        .controller!
        .text;
    await closeApp(tester);

    expect(pending.channel, CaptureChannel.ai.dbValue);
    expect(isTold, isTrue);
    expect(amount, isEmpty);
  });

  group('the instructions for the AI', () {
    setUp(() async {
      await addAccount('Tarjeta *1234 ana@example.com');
      await addAccount('Secreta', type: AccountType.saving);
    });

    testWidgets('have only the accounts and names that are checked', (
      tester,
    ) async {
      await onDb(tester, enableHiddenMode);
      addTearDown(() => HiddenModeService.instance.disableHiddenMode('123456'));
      final clipboard = FakeClipboard(tester);
      await openPages(tester, [const AiSharePage()]);

      // Without its numbers and its email
      var text = await copy(tester, clipboard);
      final isClean =
          text.contains('- Tarjeta (USD)') && !text.contains('1234');
      final hasNoEmail = !text.contains('example.com');
      final hasNoHidden = !text.contains('Secreta');

      // Without the account of bolivars
      await tester.tap(
        find.descendant(
          of: find.widgetWithText(Row, 'Banco de Venezuela (VES)'),
          matching: find.byType(Checkbox),
        ),
      );
      await settle(tester);
      text = await copy(tester, clipboard);
      final isExcluded = !text.contains('Banco de Venezuela');
      await closeApp(tester);

      expect(
        (isClean, hasNoEmail, hasNoHidden, isExcluded),
        (true, true, true, true),
      );
      expect(text, matches(RegExp('Expense categories: .*Comida')));
      // Pasting them adds nothing
      expect(AiBlock.parse(text).rows, hasLength(1));
      final imported = await onDb(
        tester,
        () => AiPasteImport.instance.import(text),
      );
      expect((imported.added.length, imported.rejected.length), (0, 1));

      // The AI is told the names that the user chose
      final answered = await onDb(tester, () async {
        final result = await AiPasteImport.instance.import(
          block([expense(5, account: 'Tarjeta (USD)')]),
        );
        return proposalById(result.added.single);
      });
      expect(answered.accountId, 'Tarjeta *1234 ana@example.com');
    });

    testWidgets('never write a name that is only a number', (tester) async {
      await onDb(tester, () => addAccount('0102-0000-00-0000000001'));
      final clipboard = FakeClipboard(tester);
      await openPages(tester, [const AiSharePage()]);

      final text = await copy(tester, clipboard);
      await closeApp(tester);

      expect(text, isNot(contains('0102')));
      expect(text, matches(RegExp(r'- Account \d \(USD\)')));
      // The number given to it is known when the AI answers
      final name = RegExp(r'- (Account \d) ').firstMatch(text)![1]!;
      final answered = await pasted(tester, [expense(5, account: name)]);
      expect(answered.single.accountId, '0102-0000-00-0000000001');
    });

    testWidgets('do not give an account left out what is of another', (
      tester,
    ) async {
      await onDb(tester, () async {
        for (final name in [
          'Banesco',
          'Banesco 5678',
          'BDV 0102',
          'BDV 0134',
        ]) {
          await addAccount(name);
        }
      });
      final clipboard = FakeClipboard(tester);
      await openPages(tester, [const AiSharePage()]);
      await uncheck(tester, 'Banesco 5678 (USD)');
      await uncheck(tester, 'BDV 0134 (USD)');

      await copy(tester, clipboard);
      await closeApp(tester);

      final rows = await pasted(tester, [
        expense(5, account: 'Banesco'),
        expense(6, account: 'BDV'),
      ]);
      expect(rows.map((p) => p.accountId), ['Banesco', 'BDV 0102']);
      // The names without numbers are not kept: they are read from the accounts
      expect((await onDb(tester, AiChoices.load)).nicknames, isEmpty);
    });

    testWidgets('keep the numbers out also when the name is erased', (
      tester,
    ) async {
      await onDb(tester, () => addAccount('Plaza 4321'));
      final clipboard = FakeClipboard(tester);
      await openPages(tester, [const AiSharePage()]);
      await tester.enterText(
        find.widgetWithText(TextField, 'Plaza 4321 (USD)'),
        '',
      );
      await settle(tester);

      final text = await copy(tester, clipboard);
      await closeApp(tester);

      expect(text, isNot(contains('4321')));
      expect(text, contains('- Plaza (USD)'));
    });

    testWidgets('leave out the saving accounts once the app locks', (
      tester,
    ) async {
      await onDb(tester, enableHiddenMode);
      addTearDown(() => HiddenModeService.instance.disableHiddenMode('123456'));
      await onDb(tester, () => HiddenModeService.instance.unlock('123456'));
      final clipboard = FakeClipboard(tester);
      await openPages(tester, [const AiSharePage()]);
      final unlocked = await copy(tester, clipboard);

      HiddenModeService.instance.lock();
      await settle(tester);
      final locked = await copy(tester, clipboard);
      await closeApp(tester);

      expect(unlocked, contains('Secreta'));
      expect(locked, isNot(contains('Secreta')));
    });

    testWidgets('do not let two accounts have the same name', (tester) async {
      final clipboard = FakeClipboard(tester);
      await openPages(tester, [const AiSharePage()]);

      await tester.enterText(
        find.widgetWithText(TextField, 'Efectivo (USD)'),
        'banco de venezuela',
      );
      await settle(tester);
      final isTold = shows('Another account already has this name');
      final canCopy = tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Copy'))
          .enabled;
      await closeApp(tester);

      expect((isTold, canCopy, clipboard.copied), (true, false, null));
    });
  });

  testWidgets('a category left out takes its subcategories with it', (
    tester,
  ) async {
    await onDb(tester, () async {
      await addCategory('Salud mental', type: CategoryType.E);
      await addCategory('Terapia', type: null, parent: 'Salud mental');
      await addTransaction('a', -30, account: 'Efectivo');
      await (db.update(db.transactions)..where((t) => t.id.equals('a'))).write(
        const TransactionsCompanion(categoryID: Value('Terapia')),
      );
    });
    final clipboard = FakeClipboard(tester);
    await openPages(tester, [const AiSharePage()]);

    await tester.tap(find.text('Categories'));
    await settle(tester);
    await tester.tap(
      find.widgetWithText(CheckboxListTile, 'Salud mental').first,
    );
    await settle(tester);
    final child = tester.widget<CheckboxListTile>(
      find.widgetWithText(CheckboxListTile, 'Salud mental > Terapia'),
    );
    final instructions = await copy(tester, clipboard);
    await closeApp(tester);

    await openPages(tester, [const AiSharePage(isSummary: true)]);
    final summary = await copy(tester, clipboard);
    await closeApp(tester);

    expect((child.value, child.onChanged), (false, null));
    expect(instructions, isNot(contains('Salud mental')));
    expect(summary, isNot(contains('Salud mental')));
    expect(summary, contains('Expenses by category:\n- Others: 30.00 USD'));
  });

  testWidgets('the summary has the accounts closed since its period started', (
    tester,
  ) async {
    final now = DateTime.now();
    final lastMonth = DateTime(now.year, now.month - 1, 15);
    await onDb(tester, () async {
      Future<void> close(String id, DateTime date) =>
          (db.update(db.accounts)..where((a) => a.id.equals(id))).write(
            AccountsCompanion(closingDate: Value(date)),
          );
      await addAccount('Vieja', iniValue: 500);
      await addAccount('Antigua');
      await addTransaction('a', -10, account: 'Efectivo', date: lastMonth);
      await addTransaction('b', -200, account: 'Vieja', date: lastMonth);
      await close('Vieja', DateTime(now.year, now.month));
      await close('Antigua', DateTime(2021));
    });
    final clipboard = FakeClipboard(tester);
    await openPages(tester, [const AiSharePage(isSummary: true)]);

    await tester.tap(find.text('Last month'));
    await settle(tester);
    final isTold = shows('Closed account');
    final text = await copy(tester, clipboard);
    await closeApp(tester);

    expect(isTold, isTrue);
    expect(text, contains('- Vieja (USD): income 0.00 USD, expenses 200.00'));
    expect(text, contains('Expenses by category:\n- category: 210.00 USD'));
    expect(text, isNot(contains('Antigua')));
  });

  testWidgets('the summary has totals, without payees or notes', (
    tester,
  ) async {
    await onDb(tester, () async {
      await addAccount('Ahorro', type: AccountType.saving, iniValue: 500);
      await addTransaction('a', -30, account: 'Efectivo');
      await addTransaction('b', 12, account: 'Efectivo');
      // Transfers are saved as positive
      await addTransaction('c', 7, account: 'Efectivo', to: 'Ahorro');
    });
    final clipboard = FakeClipboard(tester);
    await openPages(tester, [const AiSharePage(isSummary: true)]);
    await tester.tap(find.text('Last 30 days'));
    await tester.pump();

    final text = await copy(tester, clipboard);
    await closeApp(tester);

    final today = DateFormat('dd/MM/yyyy').format(DateTime.now());
    expect(
      text,
      contains(
        'Efectivo (USD): income 12.00 USD, expenses 30.00 USD, sent to other '
        'accounts 7.00 USD, received from other accounts 0.00 USD. Balance on '
        '$today: 75.00 USD.',
      ),
    );
    expect(text, contains('Ahorro (USD): income 0.00 USD'));
    expect(text, contains('Balance on $today: 507.00 USD.'));
    expect(text, contains('Expenses by category:\n- category: 30.00 USD'));
    expect(text, contains('Income by category:\n- category: 12.00 USD'));
  });
}
