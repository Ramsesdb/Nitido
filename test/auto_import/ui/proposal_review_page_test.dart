import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/transactions/auto_import/proposal_review.page.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/account/balance_correction_service.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal_status.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/services/auto_import/binance/binance_sync_state.dart';

import '../../support/app_database.dart';
import '../support/review_app.dart';

const _bank = 'Banco de Venezuela';

void main() {
  useReviewApp();

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await settle(tester);
  }

  Future<void> confirm(WidgetTester tester) async {
    await tester.tap(find.text('Confirmar y guardar').last);
    await settle(tester, 20);
  }

  Finder field(String label) =>
      find.ancestor(of: find.text(label), matching: find.byType(TextFormField));

  String textOf(WidgetTester tester, String label) =>
      tester.widget<TextFormField>(field(label)).controller!.text;

  Future<PendingImportInDB> p2p(WidgetTester tester, String type) async {
    await onDb(tester, () async {
      await addAccount('Binance', iniValue: 1000);
      await addAccount(_bank, currency: 'VES');
      await addAccount('Dollars');
      await addAccount('Euros', currency: 'EUR');
    });
    return addProposal(
      tester,
      amount: 100,
      sender: 'binance:c2c_p2p',
      type: type == 'BUY' ? TransactionType.income : TransactionType.expense,
      account: 'Binance',
      raw: jsonEncode({
        'tradeType': type,
        'asset': 'USDT',
        'fiat': 'VES',
        'amount': '100',
        'totalPrice': '40000',
      }),
    );
  }

  testWidgets('says that a movement before a correction changes nothing', (
    tester,
  ) async {
    await onDb(tester, () async {
      await db.delete(db.balanceCorrections).go();
      await addAccount('Dollars', iniValue: 100);
    });
    final item = await addProposal(tester, account: 'Dollars');

    await openPages(tester, [ProposalReviewPage(pendingImport: item)]);
    final before = find.textContaining('corrected balance').evaluate().length;
    await onDb(
      tester,
      () => BalanceCorrectionService.instance.add('Dollars', 500),
    );
    await settle(tester);
    final after = find.textContaining('balance of Dollars').evaluate().length;
    await closeApp(tester);

    expect(before, 0);
    expect(after, 1);
  });

  testWidgets('a P2P sale as a transfer uses its price in bolivars', (
    tester,
  ) async {
    final item = await p2p(tester, 'SELL');
    await openPages(tester, [ProposalReviewPage(pendingImport: item)]);
    await tap(tester, 'Transfer.');
    await tap(tester, 'Seleccionar cuenta destino');
    await tap(tester, _bank);
    await confirm(tester);
    final saved = await transactions(tester);
    await closeApp(tester);

    final transfer = saved.single;
    expect(transfer.type, TransactionType.transfer);
    expect((transfer.accountID, transfer.value), ('Binance', 100));
    expect(
      (transfer.receivingAccountID, transfer.valueInDestiny),
      (_bank, 40000),
    );
    // Without a status it is not in the stats
    expect(transfer.status, TransactionStatus.reconciled);
  });

  testWidgets('a P2P purchase as a transfer comes from the bank', (
    tester,
  ) async {
    final item = await p2p(tester, 'BUY');
    await openPages(tester, [ProposalReviewPage(pendingImport: item)]);
    await tap(tester, 'Transfer.');
    await tap(tester, 'Seleccionar cuenta');
    final offersDollars = find.text('Dollars').evaluate().isNotEmpty;
    await tap(tester, _bank);
    await confirm(tester);
    final saved = await transactions(tester);
    await closeApp(tester);

    expect(offersDollars, isFalse);
    expect((saved.single.accountID, saved.single.value), (_bank, 40000));
    expect(
      (saved.single.receivingAccountID, saved.single.valueInDestiny),
      ('Binance', 100),
    );
  });

  testWidgets('a P2P purchase paid in dollars does not reuse its price', (
    tester,
  ) async {
    final item = await p2p(tester, 'BUY');
    await openPages(tester, [ProposalReviewPage(pendingImport: item)]);
    await tap(tester, 'Transfer.');
    await tap(tester, 'VES');
    await tap(tester, 'USD');
    final amounts = (
      textOf(tester, 'Monto'),
      textOf(tester, 'Monto recibido (neto)'),
    );
    await tap(tester, 'Seleccionar cuenta');
    await tap(tester, 'Dollars');
    await confirm(tester);
    final incomplete = await transactions(tester);
    await tester.enterText(field('Monto'), '102');
    await confirm(tester);
    final saved = await transactions(tester);
    await closeApp(tester);

    expect(amounts, ('', '100.00'));
    expect(incomplete, isEmpty);
    expect((saved.single.accountID, saved.single.value), ('Dollars', 102));
    expect(
      (saved.single.receivingAccountID, saved.single.valueInDestiny),
      ('Binance', 100),
    );
  });

  testWidgets('what arrived is known before choosing the account', (
    tester,
  ) async {
    final item = await p2p(tester, 'BUY');
    await openPages(tester, [
      ProposalReviewPage(
        pendingImport: item.copyWith(accountId: const Value(null)),
      ),
    ]);
    await tap(tester, 'Transfer.');
    await tap(tester, 'Seleccionar cuenta destino');
    await tap(tester, 'Binance');
    final inBinance = textOf(tester, 'Monto recibido (neto)');
    await tap(tester, 'VES');
    await tap(tester, 'USD');
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await settle(tester);
    await tap(tester, 'VES');
    final price = textOf(tester, 'Monto');
    await closeApp(tester);

    expect((inBinance, price), ('100.00', '40000.00'));
  });

  testWidgets('going back from a transfer keeps the movement', (tester) async {
    final item = await p2p(tester, 'BUY');
    await openPages(tester, [ProposalReviewPage(pendingImport: item)]);
    await tap(tester, 'Transfer.');
    await tap(tester, 'Ingreso');
    await confirm(tester);
    final saved = await transactions(tester);
    await closeApp(tester);

    expect((saved.single.accountID, saved.single.value), ('Binance', 100));
  });

  testWidgets('the amount in an unknown currency has to be written', (
    tester,
  ) async {
    final item = await p2p(tester, 'SELL');
    await openPages(tester, [ProposalReviewPage(pendingImport: item)]);
    await tap(tester, 'Transfer.');
    await tap(tester, 'Seleccionar cuenta destino');
    await tap(tester, 'Euros');
    final suggested = textOf(tester, 'Monto recibido (neto)');
    await confirm(tester);
    await tester.enterText(field('Monto recibido (neto)'), '100');
    await confirm(tester);
    final wrong = await transactions(tester);
    await tester.enterText(field('Monto recibido (neto)'), '88');
    await confirm(tester);
    final saved = await transactions(tester);
    await closeApp(tester);

    expect(suggested, '');
    expect(wrong, isEmpty);
    expect(saved.single.valueInDestiny, 88);
  });

  testWidgets('a typed thousands separator is not read as a decimal one', (
    tester,
  ) async {
    final item = await p2p(tester, 'SELL');
    await openPages(tester, [ProposalReviewPage(pendingImport: item)]);
    await tap(tester, 'Transfer.');
    await tap(tester, 'Seleccionar cuenta destino');
    await tap(tester, _bank);
    // The way amounts are written in Venezuela
    await tester.enterText(field('Monto'), '1.000');
    await tester.enterText(field('Monto recibido (neto)'), '40.000');
    await confirm(tester);
    final saved = await transactions(tester);
    await closeApp(tester);

    expect(saved.single.value, 1000);
    expect(saved.single.valueInDestiny, 40000);
  });

  testWidgets('an amount left as captured keeps all its decimals', (
    tester,
  ) async {
    await onDb(tester, () => addAccount('Dollars'));
    // Read as typed, the three decimals would look like thousands
    final item = await addProposal(tester, account: 'Dollars', amount: 100.125);
    await openPages(tester, [ProposalReviewPage(pendingImport: item)]);
    await confirm(tester);
    final saved = await transactions(tester);
    await closeApp(tester);

    expect(saved.single.value, -100.125);
  });

  testWidgets('a transfer cannot create money', (tester) async {
    final item = await p2p(tester, 'SELL');
    await openPages(tester, [ProposalReviewPage(pendingImport: item)]);
    await tap(tester, 'Transfer.');
    await tap(tester, 'Seleccionar cuenta destino');
    await tap(tester, 'Dollars');
    final suggested = textOf(tester, 'Monto recibido (neto)');
    await tester.enterText(field('Monto'), '90');
    await confirm(tester);
    final saved = await transactions(tester);
    await closeApp(tester);

    expect(suggested, '100.00');
    expect(saved, isEmpty);
  });

  testWidgets('bolivars are not saved in an account in dollars', (
    tester,
  ) async {
    await onDb(tester, () => addAccount('Dollars'));
    final item = await addProposal(
      tester,
      account: 'Dollars',
      sender: 'com.bancodevenezuela.bdvdigital',
      channel: CaptureChannel.notification,
    );
    await openPages(tester, [ProposalReviewPage(pendingImport: item)]);
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await settle(tester);
    await tap(tester, 'VES');
    final amount = textOf(tester, 'Monto');
    await confirm(tester);
    final saved = await transactions(tester);
    await closeApp(tester);

    expect(amount, '25.00');
    expect(saved, isEmpty);
  });

  testWidgets('an account in another currency is not suggested', (
    tester,
  ) async {
    await onDb(tester, () => addAccount('Dollars'));
    final item = await addProposal(tester, currency: 'VES', account: 'Dollars');
    await openPages(tester, [ProposalReviewPage(pendingImport: item)]);
    await confirm(tester);
    final saved = await transactions(tester);
    await closeApp(tester);

    expect(saved, isEmpty);
  });

  testWidgets('a deposit of BTC keeps its decimals and its currency', (
    tester,
  ) async {
    final item = await addProposal(
      tester,
      amount: 0.01500001,
      currency: 'BTC',
      type: TransactionType.income,
    );
    await openPages(tester, [ProposalReviewPage(pendingImport: item)]);
    final error = tester.takeException();
    final amount = textOf(tester, 'Monto');
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await settle(tester);
    await tap(tester, 'USD');
    final inDollars = textOf(tester, 'Monto');
    await closeApp(tester);

    expect(error, isNull);
    expect(double.parse(amount), 0.01500001);
    expect(inDollars, '');
  });

  testWidgets('opening a proposal does not create anything', (tester) async {
    final categories = await onDb(tester, () => db.select(db.categories).get());
    final item = await addProposal(
      tester,
      sender: 'com.bancodevenezuela.bdvdigital',
      channel: CaptureChannel.notification,
      raw: r'Pago en linea con tu Tarjeta Internacional por $.10,00',
      category: null,
    );
    await openPages(tester, [ProposalReviewPage(pendingImport: item)]);
    final suggested = find.text('Ahorros').evaluate().length;
    final (accounts, after) = await onDb(
      tester,
      () async => (
        await db.select(db.accounts).get(),
        await db.select(db.categories).get(),
      ),
    );
    await closeApp(tester);

    expect(suggested, 0);
    expect(accounts, isEmpty);
    expect(after, hasLength(categories.length));
  });

  testWidgets('two taps save one transaction', (tester) async {
    await onDb(tester, () => addAccount('Binance', iniValue: 1000));
    final item = await addProposal(tester, account: 'Binance');
    await openPages(tester, [ProposalReviewPage(pendingImport: item)]);
    await tester.tap(find.text('Confirmar y guardar'));
    await tester.tap(find.text('Confirmar y guardar'));
    await settle(tester, 20);
    final saved = await transactions(tester);
    final proposal = await onDb(
      tester,
      () => db.select(db.pendingImports).getSingle(),
    );
    await closeApp(tester);

    expect(saved, hasLength(1));
    expect(proposal.status, TransactionProposalStatus.confirmed.dbValue);
    expect(proposal.createdTransactionId, saved.single.id);
  });

  testWidgets('an old screen cannot review the proposal again', (tester) async {
    await onDb(tester, () => addAccount('Binance', iniValue: 1000));
    final item = await addProposal(tester, account: 'Binance');
    await openPages(tester, [
      for (var i = 0; i < 3; i++) ProposalReviewPage(pendingImport: item),
    ]);
    await confirm(tester);
    await confirm(tester);
    // After the message of the first one
    await tester.pump(const Duration(seconds: 5));
    await settle(tester, 4);
    final isExplained = find
        .text('Esta propuesta ya habia sido revisada')
        .evaluate()
        .isNotEmpty;
    await tap(tester, 'Rechazar');
    await tap(tester, 'Rechazar');
    final saved = await transactions(tester);
    final proposal = await onDb(
      tester,
      () => db.select(db.pendingImports).getSingle(),
    );
    await closeApp(tester);

    expect(saved, hasLength(1));
    expect(isExplained, isTrue);
    expect(proposal.status, TransactionProposalStatus.confirmed.dbValue);
  });

  group('an account created after the movement gets nothing', () {
    /// Half of a sale: the order of Binance and the message of the bank, whose
    /// account was created now
    Future<({PendingImportInDB order, PendingImportInDB message})> sale(
      WidgetTester tester,
    ) async {
      await onDb(tester, () async {
        await addAccount('Binance', iniValue: 1000);
        await addAccount(
          _bank,
          currency: 'VES',
          iniValue: 100000,
          date: DateTime.now(),
        );
      });
      final order = await addProposal(
        tester,
        amount: 100,
        sender: 'binance:c2c_p2p',
        account: 'Binance',
        raw: jsonEncode({
          'tradeType': 'SELL',
          'asset': 'USDT',
          'fiat': 'VES',
          'amount': '100',
          'totalPrice': '40000',
        }),
      );
      final message = await addProposal(
        tester,
        amount: 40000,
        currency: 'VES',
        type: TransactionType.income,
        sender: '2661',
        channel: CaptureChannel.sms,
        account: _bank,
        ref: '000000000001',
      );
      return (order: order, message: message);
    }

    final explanation = find.textContaining('was opened on');

    testWidgets('from the message of the bank', (tester) async {
      final (order: _, :message) = await sale(tester);
      await openPages(tester, [ProposalReviewPage(pendingImport: message)]);
      await confirm(tester);
      final isExplained = explanation.evaluate().isNotEmpty;
      // Changing the date of the movement would count it twice
      final saysWhatToDo = find
          .textContaining('move the opening date')
          .evaluate()
          .isNotEmpty;
      final saved = await transactions(tester);
      await closeApp(tester);

      expect((isExplained, saysWhatToDo), (true, true));
      expect(saved, isEmpty);
    });

    testWidgets('by uniting the two', (tester) async {
      final (:order, message: _) = await sale(tester);
      await openPages(tester, [ProposalReviewPage(pendingImport: order)]);
      await tap(tester, 'Unite');
      await tap(tester, 'Unite');
      // The union has to finish before the database is read
      await settle(tester, 30);
      final isExplained = explanation.evaluate().isNotEmpty;
      final saved = await transactions(tester);
      await closeApp(tester);

      expect(isExplained, isTrue);
      expect(saved, isEmpty);
    });
  });

  testWidgets('a movement of a synced Binance account is saved once', (
    tester,
  ) async {
    Future<double> balance() => AccountService.instance
        .getAccountsMoney(
          accountIds: ['Binance'],
          convertToPreferredCurrency: false,
        )
        .first;

    // It has no transactions yet, and Binance has just told its balance
    await onDb(tester, () async {
      await addAccount('Binance', iniValue: 1000);
      await BinanceSyncState(db).setBalanceDate('Binance', DateTime.now());
    });
    final item = await addProposal(
      tester,
      account: 'Binance',
      ref: 'REF1@2026-01-01T00:00:00.000/E25.0',
      sender: 'binance:withdraw',
      raw: '{"transactionFee":"0.8","coin":"USDT"}',
    );
    await openPages(tester, [ProposalReviewPage(pendingImport: item)]);
    await confirm(tester);
    final saved = await transactions(tester);
    final after = await onDb(tester, balance);
    await closeApp(tester);

    expect(saved.single.value, -25);
    expect(saved.single.notes, contains('ref=REF1 comision=0.80 USDT'));
    expect(after, 1000);
  });
}
