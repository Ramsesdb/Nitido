import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/raw_capture_event.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal_status.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/services/auto_import/binance/binance_sync_state.dart';
import 'package:nitido/core/services/auto_import/review/batch_review.dart';

import '../support/app_database.dart';
import '../support/hidden_mode.dart';
import 'support/catch_up.dart';

final batch = BatchReview.instance;

Future<BatchPlan> planAll() async =>
    batch.plan([for (final p in await proposals()) p.id]);

Future<String> statusOf(String id) async => (await proposalById(id)).status;

void main() {
  useCatchUpDatabase();

  setUp(() async {
    await addAccount('bank', currency: 'VES', iniValue: 10000);
    await addAccount('dollars', iniValue: 100);
    await addRate(50, date: DateTime(2020));
  });

  Future<String> expense(
    double amount, {
    String? account = 'bank',
    String currency = 'VES',
    String? category = 'category',
    TransactionProposalStatus status = TransactionProposalStatus.pending,
    String? ref,
    DateTime? date,
    CaptureChannel channel = CaptureChannel.notification,
    String sender = 'com.bancodevenezuela.bdvdigital',
  }) async => (await addCaptured(
    amount: amount,
    account: account,
    currency: currency,
    category: category,
    status: status,
    ref: ref,
    date: date,
    channel: channel,
    sender: sender,
  )).id;

  test(
    'confirms only what needs no decision, and tells why not the rest',
    () async {
      final ready = await expense(100);
      final converted = await expense(3, currency: 'USD');
      final noAccount = await expense(101, account: null);
      final noCategory = await expense(102, category: null);
      final neutral = await expense(103, category: 'C19');
      final duplicate = await expense(
        104,
        status: TransactionProposalStatus.duplicate,
      );
      final reviewed = await expense(
        105,
        status: TransactionProposalStatus.rejected,
      );
      // Written by hand, hours before the message of the bank
      final written = await expense(106);
      await addTransaction(
        'hand',
        -106,
        account: 'bank',
        date: DateTime.now().subtract(const Duration(hours: 9)),
      );
      // The same payment by SMS and by notification
      final first = await expense(107, ref: 'A1', channel: CaptureChannel.sms);
      final second = await expense(107, ref: 'B2');
      // Of a bank without its own parser, which only the AI reads
      final noRate = await expense(108, currency: 'EUR', sender: 'bank.eur');

      final plan = await planAll();

      expect(plan.ready.map((i) => i.pending.id), {ready, converted, first});
      expect(plan.skipped, {
        SkipReason.noAccount: 1,
        SkipReason.noCategory: 2,
        SkipReason.possibleDuplicate: 3,
        SkipReason.alreadyReviewed: 1,
        SkipReason.noRate: 1,
      });
      final usd = plan.ready.firstWhere((i) => i.pending.id == converted);
      expect(usd.isConverted, isTrue);
      expect(usd.amount, 150);

      final saved = await batch.confirm(plan.ready);

      expect(saved, hasLength(3));
      expect(await balanceOf('bank'), 10000 - 100 - 150 - 106 - 107);
      for (final id in [
        noAccount,
        noCategory,
        neutral,
        written,
        second,
        noRate,
      ]) {
        expect(await statusOf(id), 'pending', reason: id);
      }
      expect(await statusOf(duplicate), 'duplicate');
      expect(await statusOf(reviewed), 'rejected');
      final confirmed = await proposalById(ready);
      expect(confirmed.status, 'confirmed');
      expect(confirmed.createdTransactionId, isNotNull);
    },
  );

  test('leaves for review what was not read for sure', () async {
    await db.delete(db.accounts).go();
    await addAccount('Banco de Venezuela', currency: 'VES', iniValue: 10000);
    // Not a movement, but it has an amount
    await catchUpCapture().handleEvent(
      RawCaptureEvent(
        rawText:
            'BDV: Tu limite para compras en cuotas es de Bs. 5.000,00. '
            'Disfrutalo en la app.',
        sender: '2661',
        receivedAt: DateTime.now(),
        channel: CaptureChannel.sms,
      ),
    );
    // As the category that the AI puts on what has none
    await db.customStatement(
      "UPDATE pendingImports SET proposedCategoryId = 'category'",
    );

    final plan = await planAll();

    expect(plan.ready, isEmpty);
    expect(plan.skipped, {SkipReason.lowConfidence: 1});
  });

  test('tapping twice saves each movement once', () async {
    await expense(10);
    await expense(20);
    final plan = await planAll();

    final results = await Future.wait([
      batch.confirm(plan.ready),
      batch.confirm(plan.ready),
    ]);

    expect(results.map((r) => r.length).toList()..sort(), [0, 2]);
    expect(await savedTransactions(), hasLength(2));
  });

  test('skips what was decided after the summary', () async {
    final id = await expense(10);
    final plan = await planAll();
    await batch.discard([id]);

    expect(await batch.confirm(plan.ready), isEmpty);
    expect(await savedTransactions(), isEmpty);
    expect(await statusOf(id), 'rejected');
  });

  test('saves nothing if one of them fails', () async {
    final ids = [
      await expense(10),
      await expense(20, account: 'dollars', currency: 'USD'),
    ];
    final plan = await planAll();
    await (db.delete(db.accounts)..where((a) => a.id.equals('dollars'))).go();

    await expectLater(batch.confirm(plan.ready), throwsA(anything));

    expect(await savedTransactions(), isEmpty);
    expect([for (final id in ids) await statusOf(id)], ['pending', 'pending']);
  });

  test('undo removes what was saved and leaves it waiting', () async {
    final ids = [await expense(10), await expense(20)];
    final saved = await batch.confirm((await planAll()).ready);

    expect(await batch.undoConfirm(saved), 2);

    expect(await savedTransactions(), isEmpty);
    expect(await balanceOf('bank'), 10000);
    for (final id in ids) {
      final row = await proposalById(id);
      expect(row.status, 'pending');
      expect(row.createdTransactionId, isNull);
    }
    // Twice does nothing
    expect(await batch.undoConfirm(saved), 0);
  });

  test('undo does not touch what was removed afterwards', () async {
    final id = await expense(10);
    final saved = await batch.confirm((await planAll()).ready);
    await TransactionService.instance.deleteTransaction(
      saved.single.transaction.id,
    );

    expect(await batch.undoConfirm(saved), 0);
    expect(await statusOf(id), 'confirmed');
  });

  test(
    'keeps the balance that Binance had already counted, also in undo',
    () async {
      await addAccount('Binance', iniValue: 500);
      await BinanceSyncState(db).setBalanceDate('Binance', DateTime.now());
      await addCaptured(
        amount: 25,
        account: 'Binance',
        currency: 'USD',
        channel: CaptureChannel.api,
        sender: 'binance:pay',
        ref: 'P1',
      );

      final saved = await batch.confirm((await planAll()).ready);
      expect(saved, hasLength(1));
      expect(await balanceOf('Binance'), 500);

      await batch.undoConfirm(saved);
      expect(await balanceOf('Binance'), 500);
    },
  );

  test('discards, also the possible duplicates, and undoes it', () async {
    final pending = await expense(10);
    final duplicate = await expense(
      11,
      status: TransactionProposalStatus.duplicate,
    );
    final confirmed = await expense(12);
    await confirmAs(await proposalById(confirmed), account: 'bank');

    final discarded = await batch.discard([pending, duplicate, confirmed]);

    expect(discarded.map((p) => p.id), unorderedEquals([pending, duplicate]));
    expect(await statusOf(pending), 'rejected');
    expect(await statusOf(confirmed), 'confirmed');

    await batch.undoDiscard(discarded);
    expect(await statusOf(pending), 'pending');
    expect(await statusOf(duplicate), 'duplicate');
  });

  test('finds what is older than a date', () async {
    final old = await expense(1, date: DateTime(2026, 1, 31, 23, 59));
    await expense(2, date: DateTime(2026, 2, 1));
    final oldDuplicate = await expense(
      3,
      date: DateTime(2025, 6, 1),
      status: TransactionProposalStatus.duplicate,
    );
    await expense(
      4,
      date: DateTime(2025, 6, 1),
      status: TransactionProposalStatus.rejected,
    );

    expect(
      await batch.toReviewBefore(DateTime(2026, 2, 1, 15)),
      unorderedEquals([old, oldDuplicate]),
    );
  });

  test('what is discarded does not come back in the next capture', () async {
    await db.delete(db.accounts).go();
    await addAccount('Banco de Venezuela', currency: 'VES');
    await addAccount('Binance');
    final capture = catchUpCapture();
    final at = DateTime.now().subtract(const Duration(minutes: 30));

    Future<void> captureAll() async {
      await captureBankIncome(capture, '100000000001', at: at);
      await captureBankPayment(capture, '200000000002', at: at, amount: 42);
      await captureP2pOrder(capture, '22000000001', at: at);
    }

    await captureAll();
    expect(await proposals(), hasLength(3));
    await batch.discard([for (final p in await proposals()) p.id]);

    await captureAll();

    final rows = await proposals();
    expect(rows, hasLength(3));
    expect(rows.every((p) => p.status == 'rejected'), isTrue);
  });

  test('what the parser reads otherwise now is left for review', () async {
    Future<String> old(double amount, String text) async => (await addCaptured(
      amount: amount,
      account: 'bank',
      currency: 'VES',
      raw: 'BDV\n$text',
    )).id;
    // As older versions read them: an income as an expense, a payment that did
    // not happen and the balance as the amount
    await old(500, 'Se acreditó en tu cuenta Bs. 500,00 Ref: 100000000011');
    await old(300, 'Tu pago realizado por Bs. 300,00 fue RECHAZADO');
    await old(
      9000,
      'Saldo disponible Bs. 9.000,00. Pago realizado por Bs. 100,00',
    );
    final right = await old(40, 'Realizaste un consumo por Bs. 40,00');

    final plan = await planAll();

    expect(plan.ready.map((i) => i.pending.id), [right]);
    expect(plan.skipped, {SkipReason.lowConfidence: 3});
  });

  test('a transfer goes to its destination with what arrives', () async {
    await addAccount('Binance', iniValue: 100);
    await addCaptured(
      amount: 10,
      account: 'Binance',
      currency: 'USD',
      type: TransactionType.transfer,
      category: null,
      sender: 'binance:c2c_p2p',
      channel: CaptureChannel.api,
      ref: 'O1',
      raw:
          '{"tradeType":"SELL","asset":"USDT","fiat":"VES","amount":"10",'
          '"totalPrice":"500"}',
    );
    final id = (await proposals()).single.id;
    expect((await planAll()).skipped, {SkipReason.noDestination: 1});

    await db.customStatement(
      "UPDATE pendingImports SET receivingAccountId = 'bank', "
      'valueInDestiny = 500 WHERE id = ?',
      [id],
    );
    final saved = await batch.confirm((await planAll()).ready);

    expect(saved.single.transaction.receivingAccountID, 'bank');
    expect(await balanceOf('bank'), 10500);
    expect(await balanceOf('Binance'), 90);
  });

  group('a payment told by SMS and by notification, to another account', () {
    const bank = 'Banco de Venezuela';
    const payroll = 'BDV Nomina';
    final at = DateTime.now().subtract(const Duration(hours: 3));

    Future<PendingImportInDB> row(String ref) async =>
        (await proposals()).singleWhere((p) => p.bankRef == ref);

    setUp(() async {
      await db.delete(db.accounts).go();
      await addAccount(bank, currency: 'VES');
      await addAccount(payroll, currency: 'VES');
      // Twice before, the user put these payments in the other account
      for (final (i, ref) in ['200000000001', '200000000002'].indexed) {
        await captureBankNotice(
          catchUpCapture(),
          ref,
          at: at.subtract(Duration(days: 3 - i)),
        );
        await confirmAs(await row(ref), account: payroll);
      }
    });

    Future<void> confirmAllAndExpectOnce() async {
      await batch.confirm((await planAll()).ready);
      expect(await balanceOf(bank) + await balanceOf(payroll), 3 * 5000);
    }

    test('is saved once, in the account that was learned', () async {
      final capture = catchUpCapture();
      await captureBankNotice(capture, '200000000003', at: at);
      await captureBankIncome(capture, '100000000003', at: at);

      // The capture keeps the account of the bank, to tell them apart
      expect((await row('100000000003')).accountId, bank);
      expect((await row('100000000003')).status, 'duplicate');
      await confirmAllAndExpectOnce();
      expect(await balanceOf(payroll), 3 * 5000);
    });

    test('is saved once when the SMS comes long after', () async {
      final capture = catchUpCapture();
      await captureBankNotice(capture, '200000000003', at: at);
      await captureBankIncome(
        capture,
        '100000000003',
        at: at.add(const Duration(minutes: 30)),
      );
      // Too late for the capture to see it
      expect((await row('100000000003')).status, 'pending');

      final plan = await planAll();
      expect(plan.ready, hasLength(1));
      expect(plan.skipped, containsPair(SkipReason.possibleDuplicate, 1));
      await confirmAllAndExpectOnce();
    });

    test('is not saved again after the first one', () async {
      final capture = catchUpCapture();
      await captureBankNotice(capture, '200000000003', at: at);
      await confirmAs(await row('200000000003'), account: payroll);
      await captureBankIncome(
        capture,
        '100000000003',
        at: at.add(const Duration(minutes: 30)),
      );

      final plan = await planAll();
      expect(plan.ready, isEmpty);
      expect(plan.skipped, containsPair(SkipReason.possibleDuplicate, 1));
      await confirmAllAndExpectOnce();
    });
  });

  test('does not save blind into an account that is hidden', () async {
    await HiddenModeService.instance.init(); // Off: nothing is hidden
    await addAccount('savings', type: AccountType.saving);
    await addCaptured(account: 'savings', ref: 'A');
    await enableHiddenMode();
    addTearDown(() => HiddenModeService.instance.disableHiddenMode('123456'));

    expect((await planAll()).skipped, {SkipReason.noAccount: 1});

    HiddenModeService.instance.unlockWithBiometric();
    expect((await planAll()).ready, hasLength(1));
  });
}
