import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/transactions/auto_import/pending_imports.page.dart';
import 'package:nitido/app/transactions/auto_import/proposal_review.page.dart';
import 'package:nitido/app/transactions/auto_import/widgets/pending_import_tile.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/raw_capture_event.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal_status.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/services/auto_import/dedupe/fingerprint_registry.dart';

import '../../support/app_database.dart';
import '../../support/hidden_mode.dart';
import '../support/catch_up.dart';
import '../support/review_app.dart';

const _bank = 'Banco de Venezuela';

void main() {
  useReviewApp();

  setUp(() async {
    await FingerprintRegistry.instance.clear();
    appStateSettings[SettingKey.nexusAiEnabled] = '0';
  });

  bool shows(String text) => find.textContaining(text).evaluate().isNotEmpty;

  /// Saving takes several round trips to the database: it has to be over before
  /// asking the database again.
  Future<bool> waitFor(WidgetTester tester, String text) async {
    for (var i = 0; i < 200 && !shows(text); i++) {
      await settle(tester, 1);
    }
    await settle(tester, 4); // Until it stops moving
    return shows(text);
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await settle(tester);
  }

  Future<void> openMenu(WidgetTester tester) async {
    await tester.tap(find.byType(PopupMenuButton<void>));
    await settle(tester);
  }

  Future<List<String>> statuses(WidgetTester tester, List<String> ids) =>
      onDb(tester, () async {
        return [for (final id in ids) (await proposalById(id)).status];
      });

  testWidgets('confirms the selected ones at once and undoes it', (
    tester,
  ) async {
    final ids = await onDb(tester, () async {
      await addAccount('Dollars', iniValue: 100);
      return [
        (await addCaptured(amount: 10, account: 'Dollars', ref: 'A')).id,
        (await addCaptured(amount: 20, account: 'Dollars', ref: 'B')).id,
        (await addCaptured(account: 'Dollars', category: null, ref: 'C')).id,
      ];
    });
    await openPages(tester, [const PendingImportsPage()]);
    await openMenu(tester);
    await tap(tester, 'Select several');
    await tester.tap(find.byIcon(Icons.select_all));
    await settle(tester);
    final selected = shows('3 selected');

    await tap(tester, 'Confirm');
    final summary = (
      await waitFor(tester, '2 movements will be saved:'),
      shows('Expenses (2) · Dollars: \$30,00') &&
          shows('Categories: category (2)'),
      shows('1 is left to review:'),
      shows('No category: 1'),
    );
    final beforeSaving = await transactions(tester);
    await tap(tester, 'Save 2');
    final message = await waitFor(tester, '2 movements saved');
    final saved = await transactions(tester);
    final after = await statuses(tester, ids);

    await tap(tester, 'Undo');
    await waitFor(tester, 'Undone');
    final undone = await transactions(tester);
    final back = await statuses(tester, ids);
    await closeApp(tester);

    expect(selected, isTrue);
    expect(summary, (true, true, true, true));
    expect(beforeSaving, isEmpty);
    expect(saved.map((t) => t.value).toList()..sort(), [-20, -10]);
    expect(after, ['confirmed', 'confirmed', 'pending']);
    expect(message, isTrue);
    expect(undone, isEmpty);
    expect(back, ['pending', 'pending', 'pending']);
  });

  testWidgets('discards the ones older than a date and brings them back', (
    tester,
  ) async {
    final ids = await onDb(tester, () async {
      final old = await addCaptured(
        ref: 'A',
        date: DateTime.now().subtract(const Duration(days: 10)),
      );
      final recent = await addCaptured(ref: 'B', date: DateTime.now());
      return [old.id, recent.id];
    });
    await openPages(tester, [const PendingImportsPage()]);
    await openMenu(tester);
    await tap(tester, 'Discard older than a date');
    await tap(tester, 'OK');
    final asked = await waitFor(tester, 'Discard 1 proposal?');
    await tap(tester, 'Discard');
    final message = await waitFor(tester, '1 proposal discarded');
    final discarded = await statuses(tester, ids);
    await tap(tester, 'Undo');
    await waitFor(tester, 'Undone');
    final back = await statuses(tester, ids);
    await closeApp(tester);

    expect(asked, isTrue);
    expect(discarded, [
      TransactionProposalStatus.rejected.dbValue,
      TransactionProposalStatus.pending.dbValue,
    ]);
    expect(message, isTrue);
    expect(back, ['pending', 'pending']);
  });

  testWidgets('selects with a long press, and going back only leaves it', (
    tester,
  ) async {
    final ids = await onDb(tester, () async {
      return [
        (await addCaptured(amount: 10, ref: 'A')).id,
        (await addCaptured(amount: 20, ref: 'B')).id,
      ];
    });
    await openPages(tester, [const PendingImportsPage()]);
    await tester.longPress(find.textContaining('10,00'));
    await settle(tester);
    final one = shows('1 selected');
    await tester.binding.handlePopRoute();
    await settle(tester);
    final left = (shows('selected'), shows('Bandeja de auto-import'));

    await tester.longPress(find.textContaining('20,00'));
    await settle(tester);
    await tap(tester, 'Discard');
    await tap(tester, 'Discard');
    await waitFor(tester, '1 proposal discarded');
    final after = await statuses(tester, ids);
    await closeApp(tester);

    expect(one, isTrue);
    expect(left, (false, true));
    expect(after, ['pending', 'rejected']);
  });

  testWidgets('shows the category learned for the payee, and forgets it', (
    tester,
  ) async {
    final item = await onDb(tester, () async {
      await addAccount('Dollars');
      await addCategory('groceries', type: CategoryType.E);
      await confirmAs(
        await addCaptured(counterparty: 'Farmatodo', ref: 'A'),
        account: 'Dollars',
        category: 'groceries',
      );
      return addCaptured(
        counterparty: 'FARMATODO',
        category: null,
        account: 'Dollars',
        ref: 'B',
      );
    });
    await openPages(tester, [ProposalReviewPage(pendingImport: item)]);
    final learned = (
      await waitFor(tester, 'As the last time with this payee'),
      shows('groceries'),
    );
    await tap(tester, 'Forget');
    await waitFor(tester, 'It will not be proposed for this payee anymore');
    final forgotten = (
      shows('As the last time with this payee'),
      shows('Sin categoria'),
    );
    await closeApp(tester);
    await openPages(tester, [ProposalReviewPage(pendingImport: item)]);
    final again = shows('As the last time with this payee');
    await closeApp(tester);

    expect(learned, (true, true));
    expect(forgotten, (false, true));
    expect(again, isFalse);
  });

  testWidgets('forgets an account that was learned alone', (tester) async {
    Future<PendingImportInDB> purchase(String ref) async {
      await catchUpCapture().handleEvent(
        RawCaptureEvent(
          rawText:
              'Operaciones\nRealizaste un consumo de FARMATODO por '
              'Bs. 1.200,00 Ref: $ref',
          sender: 'com.bancodevenezuela.bdvdigital',
          receivedAt: DateTime.now(),
          channel: CaptureChannel.notification,
        ),
      );
      return (await proposals()).singleWhere((p) => p.bankRef == ref);
    }

    final item = await onDb(tester, () async {
      await addAccount(_bank, currency: 'VES');
      await addAccount('BDV Nomina', currency: 'VES');
      // The neutral category is not learned
      await confirmAs(
        await purchase('111111111111'),
        account: 'BDV Nomina',
        category: 'C19',
      );
      return purchase('222222222222');
    });
    await openPages(tester, [ProposalReviewPage(pendingImport: item)]);
    final learned = (
      await waitFor(tester, 'As the last time with this payee'),
      shows('BDV Nomina'),
    );
    await tap(tester, 'Forget');
    await waitFor(tester, 'It will not be proposed for this payee anymore');
    final stillShown = shows('BDV Nomina');
    // The one of the bank is back
    await tap(tester, 'Confirmar y guardar');
    await waitFor(tester, 'Transaccion registrada');
    final saved = await transactions(tester);
    await closeApp(tester);

    expect(learned, (true, true));
    expect(stillShown, isFalse);
    expect(saved.map((t) => t.accountID).toList()..sort(), [
      'BDV Nomina',
      _bank,
    ]);
  });

  testWidgets('does not keep the learned category when the type changes', (
    tester,
  ) async {
    final item = await onDb(tester, () async {
      await addAccount('Dollars');
      await addCategory('groceries', type: CategoryType.E);
      await confirmAs(
        await addCaptured(counterparty: 'Farmatodo', ref: 'A'),
        account: 'Dollars',
        category: 'groceries',
      );
      return addCaptured(
        counterparty: 'Farmatodo',
        category: null,
        account: 'Dollars',
        ref: 'B',
      );
    });
    await openPages(tester, [ProposalReviewPage(pendingImport: item)]);
    await waitFor(tester, 'As the last time with this payee');
    await tap(tester, 'Ingreso');
    final cleared = shows('Sin categoria');
    await tap(tester, 'Confirmar y guardar');
    await waitFor(tester, 'Transaccion registrada');
    final saved = await transactions(tester);
    await closeApp(tester);

    expect(cleared, isTrue);
    final income = saved.singleWhere((t) => t.type == TransactionType.income);
    expect(income.categoryID, 'C03');
  });

  testWidgets('does not fill in an account that is hidden', (tester) async {
    final item = await onDb(tester, () async {
      await HiddenModeService.instance.init(); // Off: nothing is hidden
      await addAccount('Binance', iniValue: 100);
      // The only one in bolivars: the capture takes it for the destination
      await addAccount('Secret', currency: 'VES', type: AccountType.saving);
      await enableHiddenMode();
      await captureP2pOrder(
        catchUpCapture(),
        'O1',
        at: DateTime.now().subtract(const Duration(minutes: 30)),
      );
      return (await proposals()).single;
    });
    addTearDown(() => HiddenModeService.instance.disableHiddenMode('123456'));

    await openPages(tester, [ProposalReviewPage(pendingImport: item)]);
    final shown = (shows('Secret'), shows('Seleccionar cuenta destino'));
    await closeApp(tester);

    expect(item.receivingAccountId, 'Secret');
    expect(shown, (false, true));
  });

  testWidgets('leaves as it was what had already been reviewed', (
    tester,
  ) async {
    final item = await onDb(tester, () async {
      await addAccount('Dollars');
      await addCategory('health', type: CategoryType.E);
      final old = await addCaptured(
        counterparty: 'Farmatodo',
        category: null,
        account: 'Dollars',
        ref: 'A',
      );
      await confirmAs(old, account: 'Dollars', category: 'category');
      await confirmAs(
        await addCaptured(counterparty: 'Farmatodo', ref: 'B'),
        account: 'Dollars',
        category: 'health',
      );
      return proposalById(old.id);
    });
    await openPages(tester, [ProposalReviewPage(pendingImport: item)]);
    final shown = (shows('health'), shows('Sin categoria'));
    await closeApp(tester);

    expect(shown, (false, true));
  });

  Future<List<PendingImportInDB>> saleAndItsMoney(WidgetTester tester) =>
      onDb(tester, () async {
        await addAccount('Binance', iniValue: 100);
        await addAccount(_bank, currency: 'VES');
        await addRate(500, date: DateTime(2020));
        final capture = catchUpCapture();
        final now = DateTime.now();
        await captureP2pOrder(
          capture,
          'O1',
          at: now.subtract(const Duration(minutes: 30)),
        );
        await captureBankIncome(
          capture,
          '111',
          at: now.subtract(const Duration(minutes: 20)),
        );
        final rows = await proposals();
        return [
          rows.singleWhere((p) => p.type == 'T'),
          rows.singleWhere((p) => p.type == 'I'),
        ];
      });

  testWidgets('says in the summary what arrives of a transfer', (tester) async {
    await onDb(tester, () async {
      await addAccount('Binance', iniValue: 100);
      await addAccount(_bank, currency: 'VES');
      for (final order in ['O1', 'O2']) {
        await captureP2pOrder(
          catchUpCapture(),
          order,
          at: DateTime.now().subtract(const Duration(minutes: 30)),
        );
      }
    });
    await openPages(tester, [const PendingImportsPage()]);
    await openMenu(tester);
    await tap(tester, 'Select several');
    await tester.tap(find.byIcon(Icons.select_all));
    await settle(tester);
    await tap(tester, 'Confirm');
    final summary = await waitFor(
      tester,
      'Transfers (2) · Binance → $_bank: \$20,00 → Bs. 10.000,00',
    );
    await tap(tester, 'Cancel');
    await closeApp(tester);

    expect(summary, isTrue);
  });

  testWidgets('shows a P2P order as a transfer in the inbox', (tester) async {
    await saleAndItsMoney(tester);
    await openPages(tester, [const PendingImportsPage()]);
    final title = find
        .descendant(
          of: find.byType(PendingImportTile),
          matching: find.text('Transfer \$10,00 → Bs. 5.000,00'),
        )
        .evaluate()
        .length;
    await closeApp(tester);

    expect(title, 1);
  });

  testWidgets('unites the bank money with the order and undoes it', (
    tester,
  ) async {
    final [order, money] = await saleAndItsMoney(tester);
    await openPages(tester, [ProposalReviewPage(pendingImport: money)]);
    final offered = (
      await waitFor(tester, 'Is it the same money?'),
      shows('P2P sale'),
    );
    await tap(tester, 'Unite');
    final asked = await waitFor(
      tester,
      'From Binance to $_bank: \$10,00 → Bs. 5.000,00',
    );
    final beforeUniting = await transactions(tester);
    await tap(tester, 'Unite');
    await waitFor(tester, 'United into a transfer');
    // The page closes, and the message stays with the action to undo
    await settle(tester, 10);
    final saved = await transactions(tester);
    final after = await statuses(tester, [order.id, money.id]);
    await tap(tester, 'Undo');
    await waitFor(tester, 'Undone');
    final undone = await transactions(tester);
    final back = await statuses(tester, [order.id, money.id]);
    await closeApp(tester);

    expect(offered, (true, true));
    expect(asked, isTrue);
    expect(beforeUniting, isEmpty);
    final transfer = saved.single;
    expect(transfer.type, TransactionType.transfer);
    expect(
      (transfer.accountID, transfer.value, transfer.valueInDestiny),
      ('Binance', 10, 5000),
    );
    expect(transfer.receivingAccountID, _bank);
    expect(after, ['confirmed', 'confirmed']);
    expect(undone, isEmpty);
    expect(back, ['pending', 'pending']);
  });

  testWidgets('asks before saving apart what may be the same money', (
    tester,
  ) async {
    final [_, money] = await saleAndItsMoney(tester);
    await openPages(tester, [ProposalReviewPage(pendingImport: money)]);
    await waitFor(tester, 'Is it the same money?');
    await tap(tester, 'Confirmar y guardar');
    final asked = await waitFor(tester, 'Save separately?');
    await tap(tester, 'Cancel');
    final canceled = await transactions(tester);
    await tap(tester, 'Confirmar y guardar');
    await waitFor(tester, 'Save separately?');
    await tap(tester, 'Save separately');
    await waitFor(tester, 'Transaccion registrada');
    final saved = await transactions(tester);
    await closeApp(tester);

    expect(asked, isTrue);
    expect(canceled, isEmpty);
    expect(saved.single.type, TransactionType.income);
    expect(saved.single.accountID, _bank);
  });
}
