import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/accounts/statement_import/screens/success.page.dart';
import 'package:nitido/app/accounts/statement_import/statement_import_flow.dart';
import 'package:nitido/app/accounts/statement_import/widgets/row_tile.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/account/balance_correction_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/presentation/widgets/retroactive_preview_dialog.dart';
import 'package:nitido/core/services/attachments/attachment_model.dart';
import 'package:nitido/core/services/attachments/attachments_service.dart';
import 'package:nitido/core/services/statement_import/models/extracted_row.dart';
import 'package:nitido/core/services/statement_import/models/matching_result.dart';
import 'package:nitido/core/services/statement_import/statement_batches_service.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../support/app_database.dart';
import '../support/app_widgets.dart';

final _june = DateTime(2026, 6);

MatchingResult _row(
  String id, {
  double amount = 10,
  DateTime? date,
  bool exists = false,
  bool isDateUnknown = false,
}) => MatchingResult(
  row: ExtractedRow(
    id: id,
    amount: amount,
    kind: 'expense',
    date: date ?? DateTime(2026, 6, 10),
    description: id,
    isDateUnknown: isDateUnknown,
  ),
  existsInApp: exists,
  isPreFresh: false,
);

void main() {
  useAppDatabase();
  setUp(setUpAppWidgets);

  Future<StatementImportFlowState> open(
    WidgetTester tester,
    List<MatchingResult> results, {
    String currency = 'USD',
    double iniValue = 1000,
    DateTime? date,
    DateTime? trackedSince,
    Future<void> Function()? before,
  }) async {
    late Account account;
    await tester.runAsync(() async {
      await addAccount(
        'bank',
        currency: currency,
        iniValue: iniValue,
        date: date ?? DateTime(2026),
        trackedSince: trackedSince,
      );
      await before?.call();
      account = await readAccount('bank');
    });

    await openApp(tester, StatementImportFlow(account: account));
    final flow = tester.state<StatementImportFlowState>(
      find.byType(StatementImportFlow),
    );
    flow.onMatchingComplete(results);
    return flow;
  }

  /// Opens the last step with all the rows and presses the button
  Future<StatementImportFlowState> import(
    WidgetTester tester,
    List<MatchingResult> rows, {
    String currency = 'USD',
    DateTime? date,
    DateTime? trackedSince,
    double iniValue = 1000,
    Future<void> Function()? before,
  }) async {
    final flow = await open(
      tester,
      rows,
      currency: currency,
      iniValue: iniValue,
      date: date,
      trackedSince: trackedSince,
      before: before,
    );
    flow.goToConfirm(approved: rows, modes: {});
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.statement_import.confirm.import_cta));
    return flow;
  }

  bool has(Finder finder) => finder.evaluate().isNotEmpty;

  Future<void> answer(WidgetTester tester, String button) async {
    await settle(tester, done: () => has(find.text(button)));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text(button));
  }

  Future<void> waitForSuccess(WidgetTester tester) async {
    await settle(tester, done: () => has(find.byType(SuccessPage)));
    expect(find.byType(SuccessPage), findsOneWidget);
  }

  Future<({double balance, DateTime date, DateTime? trackedSince})> state(
    WidgetTester tester,
  ) async => (await tester.runAsync(() async {
    final account = await readAccount('bank');
    return (
      balance: await AccountService.instance
          .getAccountMoney(account: account)
          .first,
      date: account.date,
      trackedSince: account.trackedSince,
    );
  }))!;

  group('review', () {
    Map<String, bool> selection(WidgetTester tester) => {
      for (final tile in tester.widgetList<RowTile>(find.byType(RowTile)))
        tile.result.row.id: tile.selected,
    };

    testWidgets('does not import what the app already has', (tester) async {
      final flow = await open(tester, [
        _row('old', exists: true),
        _row('unclear', isDateUnknown: true),
        _row('new'),
      ]);
      flow.goToReview();
      await tester.pumpAndSettle();

      expect(
        find.text(t.statement_import.review.existing_skipped(n: 1)),
        findsOneWidget,
      );
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      final approved = flow.approvedResults!.map((r) => r.row.id).toList();
      await closeApp(tester);

      expect(approved, ['new']);
    });

    testWidgets('keeps the choices when coming back to it', (tester) async {
      final flow = await open(tester, [_row('a'), _row('b')]);
      flow.goToReview();
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(RowTile, 'a'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      flow.backToReview();
      await tester.pumpAndSettle();
      final selected = selection(tester);
      await closeApp(tester);

      expect(selected, {'a': false, 'b': true});
    });

    testWidgets('uses the tracking date configured from it', (tester) async {
      final flow = await open(tester, [
        _row('may', date: DateTime(2026, 5, 10)),
      ]);
      await tester.runAsync(() async {
        await AccountService.instance.updateAccount(
          flow.account.copyWith(trackedSince: Value(_june)),
        );
        await flow.refreshAccount();
      });
      flow.goToReview();
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.statement_import.modes.informative));
      await tester.pumpAndSettle();
      final selected = selection(tester);
      await closeApp(tester);

      expect(selected, {'may': true});
    });

    testWidgets('looks for the transaction of a corrected date', (
      tester,
    ) async {
      final flow = await open(
        tester,
        [
          _row('repeated', isDateUnknown: true),
          _row('other', amount: 7, isDateUnknown: true),
        ],
        before: () => addTransaction(
          'tx',
          -10,
          account: 'bank',
          date: DateTime(2026, 5, 3, 9),
        ),
      );
      await tester.runAsync(() async {
        await flow.updateRowDate('repeated', DateTime(2026, 5, 3));
        await flow.updateRowDate('other', DateTime(2026, 5, 4));
      });
      final results = {
        for (final r in flow.matchingResults!)
          r.row.id: (r.row.date, r.row.isDateUnknown, r.existsInApp),
      };
      final deselected = {...flow.deselectedRowIds};
      await closeApp(tester);

      expect(results, {
        'repeated': (DateTime(2026, 5, 3), false, true),
        'other': (DateTime(2026, 5, 4), false, false),
      });
      expect(deselected, {'repeated'});
    });

    testWidgets('shows the year when it is not the current one', (
      tester,
    ) async {
      await openApp(
        tester,
        RowTile(
          result: _row('a', date: DateTime(2020, 4, 10)),
          selected: true,
          onToggle: () {},
        ),
      );

      expect(find.text('10/04/2020 00:00'), findsOneWidget);
      await closeApp(tester);
    });
  });

  group('older than the tracking date', () {
    testWidgets('shows the balances that the account will have', (
      tester,
    ) async {
      await import(
        tester,
        [_row('r', amount: 12000, date: DateTime(2026, 5, 10))],
        currency: 'VES',
        iniValue: 40000,
        trackedSince: _june,
        before: () async {
          await addRate(100, date: DateTime(2020));
          await addTransaction(
            'old',
            -3000,
            account: 'bank',
            date: DateTime(2026, 5, 20),
          );
        },
      );
      final finder = find.byType(RetroactivePreviewDialog);
      await settle(tester, done: () => has(finder));
      final dialog = tester.widget<RetroactivePreviewDialog>(finder);
      await closeApp(tester);

      expect(
        (dialog.currentBalance, dialog.simulatedBalance, dialog.newVisibleRows),
        (40000, 25000, 2),
      );
    });

    testWidgets('undoing the import restores the account', (tester) async {
      final flow = await import(
        tester,
        [_row('r', amount: 100, date: DateTime(2026, 5, 10))],
        trackedSince: _june,
        before: () => addTransaction(
          'old',
          -300,
          account: 'bank',
          date: DateTime(2026, 5, 20),
        ),
      );
      await answer(tester, t.account.retroactive.accept);
      await waitForSuccess(tester);
      final batchId = flow.batchId!;
      await closeApp(tester);

      expect(await state(tester), (
        balance: 600.0,
        date: DateTime(2026),
        trackedSince: DateTime(2026, 5, 10),
      ));

      await tester.runAsync(
        () => StatementBatchesService.instance.undo(batchId),
      );

      expect(await state(tester), (
        balance: 1000.0,
        date: DateTime(2026),
        trackedSince: _june,
      ));
    });

    testWidgets('a failed import does not touch the account', (tester) async {
      await import(
        tester,
        [_row('r', amount: 100, date: DateTime(2026, 5, 10))],
        trackedSince: _june,
        before: () => db.customStatement(
          'CREATE TRIGGER boom BEFORE INSERT ON transactions '
          "BEGIN SELECT RAISE(ABORT, 'boom'); END",
        ),
      );
      await answer(tester, t.account.retroactive.accept);
      await settle(tester, done: () => has(find.textContaining('boom')));
      expect(find.textContaining('boom'), findsOneWidget);
      await closeApp(tester);
      await tester.runAsync(() => db.customStatement('DROP TRIGGER boom'));

      expect(await state(tester), (
        balance: 1000.0,
        date: DateTime(2026),
        trackedSince: _june,
      ));
    });
  });

  group('older than the account', () {
    final rows = [
      _row('may', amount: 300, date: DateTime(2026, 5, 15)),
      _row('july', amount: 50, date: DateTime(2026, 7, 2)),
    ];

    testWidgets('can be already included in its balance', (tester) async {
      final flow = await import(tester, rows, date: _june);
      await answer(tester, t.statement_import.confirm.before_opening_yes);
      await waitForSuccess(tester);
      final batchId = flow.batchId!;
      await closeApp(tester);

      // Only the one of July is new
      expect(await state(tester), (
        balance: 950.0,
        date: DateTime(2026, 5, 15),
        trackedSince: _june,
      ));

      await tester.runAsync(
        () => StatementBatchesService.instance.undo(batchId),
      );

      expect(await state(tester), (
        balance: 1000.0,
        date: _june,
        trackedSince: null,
      ));
    });

    testWidgets('do not change a balance that already had older ones', (
      tester,
    ) async {
      final flow = await import(
        tester,
        [_row('may', amount: 50, date: DateTime(2026, 5, 10))],
        date: _june,
        before: () => addTransaction(
          'old',
          -300,
          account: 'bank',
          date: DateTime(2026, 5, 15),
        ),
      );
      await settle(tester, done: () => has(find.byType(AlertDialog)));
      expect(find.textContaining('700.00'), findsOneWidget);
      await answer(tester, t.statement_import.confirm.before_opening_yes);
      await waitForSuccess(tester);
      final batchId = flow.batchId!;
      await closeApp(tester);

      expect(await state(tester), (
        balance: 700.0,
        date: DateTime(2026, 5, 10),
        trackedSince: _june,
      ));

      await tester.runAsync(
        () => StatementBatchesService.instance.undo(batchId),
      );
      final account = await tester.runAsync(() => readAccount('bank'));

      expect(account!.iniValue, 1000);
      expect(await state(tester), (
        balance: 700.0,
        date: _june,
        trackedSince: null,
      ));
    });

    testWidgets('can change its balance', (tester) async {
      await import(tester, rows, date: _june);
      await settle(tester, done: () => has(find.byType(AlertDialog)));
      expect(find.textContaining('650.00'), findsOneWidget);
      await answer(tester, t.statement_import.confirm.before_opening_no);
      await waitForSuccess(tester);
      await closeApp(tester);

      expect(await state(tester), (
        balance: 650.0,
        date: DateTime(2026, 5, 15),
        trackedSince: null,
      ));
    });

    testWidgets('are not imported if the user cancels', (tester) async {
      await import(tester, rows, date: _june);
      await answer(tester, t.ui_actions.cancel);
      await settle(tester, times: 10);
      final saved = await tester.runAsync(
        () => db.select(db.transactions).get(),
      );
      await closeApp(tester);

      expect(saved, isEmpty);
      expect((await state(tester)).date, _june);
    });

    testWidgets('keep the new dates if another transaction needs them', (
      tester,
    ) async {
      final flow = await import(tester, rows, date: _june);
      await answer(tester, t.statement_import.confirm.before_opening_yes);
      await waitForSuccess(tester);
      final batchId = flow.batchId!;
      await closeApp(tester);

      await tester.runAsync(() async {
        final later = await addTransaction(
          'later',
          -20,
          account: 'bank',
          date: DateTime(2026, 5, 20),
        );
        await db
            .update(db.transactions)
            .replace(
              later.copyWith(
                createdAt: DateTime.now().add(const Duration(minutes: 1)),
              ),
            );
        await StatementBatchesService.instance.undo(batchId);
      });

      expect(await state(tester), (
        balance: 1000.0,
        date: DateTime(2026, 5, 15),
        trackedSince: _june,
      ));
    });
  });

  group('with a corrected balance', () {
    Future<void> correct(double value, DateTime date) =>
        BalanceCorrectionService.instance.add('bank', value, date: date);

    testWidgets('only the later rows change it, when tracking older ones', (
      tester,
    ) async {
      await import(
        tester,
        [_row('r', amount: 100, date: DateTime(2026, 5, 10))],
        trackedSince: _june,
        before: () async {
          await addTransaction(
            'old',
            -300,
            account: 'bank',
            date: DateTime(2026, 5, 20),
          );
          await correct(800, DateTime(2026, 5, 25));
        },
      );
      final finder = find.byType(RetroactivePreviewDialog);
      await settle(tester, done: () => has(finder));
      final dialog = tester.widget<RetroactivePreviewDialog>(finder);
      await closeApp(tester);

      expect((dialog.currentBalance, dialog.simulatedBalance), (800, 800));
    });

    testWidgets('only the later rows change it, when opening it earlier', (
      tester,
    ) async {
      await import(
        tester,
        [
          _row('may', amount: 300, date: DateTime(2026, 5, 15)),
          _row('july', amount: 50, date: DateTime(2026, 7, 2)),
        ],
        date: _june,
        before: () => correct(500, DateTime(2026, 6, 20)),
      );
      await settle(tester, done: () => has(find.byType(AlertDialog)));
      expect(find.textContaining('450.00'), findsOneWidget);
      await answer(tester, t.statement_import.confirm.before_opening_no);
      await waitForSuccess(tester);
      await closeApp(tester);

      expect((await state(tester)).balance, 450);
    });

    testWidgets('the balances of before are kept', (tester) async {
      await import(
        tester,
        [_row('may', amount: 50, date: DateTime(2026, 5, 10))],
        date: _june,
        before: () async {
          await addTransaction(
            'old',
            -300,
            account: 'bank',
            date: DateTime(2026, 5, 15),
          );
          await correct(500, DateTime(2026, 6, 20));
        },
      );
      await answer(tester, t.statement_import.confirm.before_opening_yes);
      await waitForSuccess(tester);
      await closeApp(tester);

      final before = await tester.runAsync(
        () => AccountService.instance
            .getAccountsMoney(
              accountIds: ['bank'],
              date: DateTime(2026, 6, 10),
              convertToPreferredCurrency: false,
            )
            .first,
      );
      expect(before, 700);
      expect((await state(tester)).balance, 500);
    });
  });

  test('undoing an import deletes the attachments of its rows', () async {
    await addAccount('bank');
    final template = await addTransaction('imported', -5, account: 'bank');
    await db.delete(db.transactions).go();

    final batchId = await StatementBatchesService.instance.commit(
      accountId: 'bank',
      transactionsToInsert: [template],
      activeModes: const ['missing'],
    );
    final batch = await db.select(db.statementImportBatches).getSingle();
    expect(StatementBatchesService.instance.decodeModes(batch), ['missing']);

    final source = File(
      '${Directory.systemTemp.createTempSync('nitido_').path}/a.bin',
    )..writeAsStringSync('receipt');
    final attachments = AttachmentsService.instance;
    final file = await attachments.resolveFile(
      await attachments.attach(
        ownerType: AttachmentOwnerType.transaction,
        ownerId: 'imported',
        sourceFile: source,
      ),
    );
    expect(file.existsSync(), isTrue);

    await StatementBatchesService.instance.undo(batchId);

    expect(await db.select(db.transactions).get(), isEmpty);
    expect(await db.select(db.attachments).get(), isEmpty);
    expect(file.existsSync(), isFalse);
  });
}
