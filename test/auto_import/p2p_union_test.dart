import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal_status.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/services/auto_import/binance/binance_sync_state.dart';
import 'package:nitido/core/services/auto_import/review/batch_review.dart';
import 'package:nitido/core/services/auto_import/review/p2p_union.dart';

import '../support/app_database.dart';
import '../support/hidden_mode.dart';
import 'support/catch_up.dart';

const bank = 'Banco de Venezuela';
const coins = 'Binance';
final union = P2pUnion.instance;

/// An order of 10 USDT for Bs 5.000, half an hour ago.
DateTime get orderTime => DateTime.now().subtract(const Duration(minutes: 30));
DateTime get bankTime => DateTime.now().subtract(const Duration(minutes: 20));

Future<PendingImportInDB> orderRow() async =>
    (await proposals()).singleWhere((p) => p.sender == 'binance:c2c_p2p');

Future<List<PendingImportInDB>> bankRows() async => [
  for (final p in await proposals())
    if (p.sender != 'binance:c2c_p2p') p,
];

Future<P2pJoin> unite(P2pCandidate candidate) async {
  final accounts = await union.accountsFor(candidate);
  final join = await union.join(
    candidate,
    cryptoAccountId: accounts.crypto!,
    bankAccountId: accounts.bank!,
  );
  return join!;
}

Future<double> totalInDollars() async =>
    await balanceOf(coins) + await balanceOf(bank) / 500;

Future<void> confirmAll() async {
  final batch = BatchReview.instance;
  final plan = await batch.plan([for (final p in await proposals()) p.id]);
  expect(await batch.confirm(plan.ready), isNotEmpty);
}

void main() {
  useCatchUpDatabase();

  setUp(() async {
    await addAccount(coins, iniValue: 100);
    await addAccount(bank, currency: 'VES');
    await addRate(500, date: DateTime(2020));
  });

  group('the order is proposed as a transfer', () {
    test('from Binance to the bank in a sale', () async {
      await captureP2pOrder(catchUpCapture(), 'O1', at: orderTime);

      final row = await orderRow();
      expect(row.type, 'T');
      expect(row.accountId, coins);
      expect(row.receivingAccountId, bank);
      expect(row.amount, 10);
      expect(row.currencyId, 'USD');
      expect(row.valueInDestiny, 5000);
    });

    test('from the bank to Binance in a purchase', () async {
      await captureP2pOrder(
        catchUpCapture(),
        'O1',
        at: orderTime,
        isSale: false,
      );

      final row = await orderRow();
      expect(row.type, 'T');
      expect(row.accountId, bank);
      expect(row.receivingAccountId, coins);
      expect(row.amount, 5000);
      expect(row.currencyId, 'VES');
      expect(row.valueInDestiny, 10);
    });

    test('as a possible duplicate if its money is already written', () async {
      // The next day, too late to be offered as the other side
      await addTransaction(
        'hand',
        5000,
        account: bank,
        date: orderTime.add(const Duration(hours: 15)),
      );

      await captureP2pOrder(catchUpCapture(), 'O1', at: orderTime);

      final row = await orderRow();
      expect(row.status, 'duplicate');
      expect(await union.candidatesFor(row), isEmpty);
    });

    test('also when the account of the bank is not known', () async {
      await addAccount('Mercantil', currency: 'VES');
      // What paid a purchase, written by hand
      await addTransaction(
        'hand',
        -5000,
        account: 'Mercantil',
        date: orderTime,
      );

      await captureP2pOrder(
        catchUpCapture(),
        'O1',
        at: orderTime,
        isSale: false,
      );

      expect((await orderRow()).accountId, isNull);
      expect((await orderRow()).status, 'duplicate');
    });

    test('not a duplicate of a transfer between other accounts', () async {
      await addAccount('A');
      await addAccount('B');
      await addTransaction(
        'other',
        10,
        account: 'A',
        to: 'B',
        valueInDestiny: 10,
        date: orderTime,
      );

      await captureP2pOrder(catchUpCapture(), 'O1', at: orderTime);

      expect((await orderRow()).status, 'pending');
    });

    test('without guessing the bank account among several', () async {
      await addAccount('Mercantil', currency: 'VES');

      await captureP2pOrder(catchUpCapture(), 'O1', at: orderTime);

      final row = await orderRow();
      expect(row.receivingAccountId, isNull);
    });
  });

  test(
    'unites a sale with the money that arrives later, and undoes it',
    () async {
      final capture = catchUpCapture();
      await captureP2pOrder(capture, 'O1', at: orderTime);
      await captureBankIncome(capture, '100000000001', at: bankTime);

      final fromBank = await union.candidatesFor((await bankRows()).single);
      final fromOrder = await union.candidatesFor(await orderRow());
      expect(fromBank, hasLength(1));
      expect(fromOrder, hasLength(1));
      final total = await totalInDollars();

      final join = await unite(fromBank.single);

      final transfer = (await savedTransactions()).single;
      expect(transfer.type, TransactionType.transfer);
      expect(transfer.accountID, coins);
      expect(transfer.receivingAccountID, bank);
      expect(transfer.value, 10);
      expect(transfer.valueInDestiny, 5000);
      expect(transfer.notes, contains('ref=O1'));
      expect(transfer.notes, contains('ref=100000000001'));
      for (final row in await proposals()) {
        expect(row.status, 'confirmed');
        expect(row.createdTransactionId, transfer.id);
      }
      expect(await balanceOf(coins), 90);
      expect(await balanceOf(bank), 5000);
      // The same money, only in another account
      expect(await totalInDollars(), total);

      expect(await union.undo(join), isTrue);
      expect(await savedTransactions(), isEmpty);
      expect((await proposals()).map((p) => p.status), ['pending', 'pending']);
      expect((await proposals()).map((p) => p.createdTransactionId), [
        null,
        null,
      ]);
      expect(await balanceOf(coins), 100);
      expect(await balanceOf(bank), 0);
    },
  );

  test(
    'turns the income already confirmed into the transfer, and undoes it',
    () async {
      final capture = catchUpCapture();
      await captureBankIncome(capture, '100000000001', at: bankTime);
      await confirmAs((await bankRows()).single, account: bank);
      final income = (await savedTransactions()).single;
      await captureP2pOrder(capture, 'O1', at: orderTime);

      final candidates = await union.candidatesFor(await orderRow());
      expect(candidates, hasLength(1));
      expect(candidates.single.saved, income);

      final join = await unite(candidates.single);

      final transfer = (await savedTransactions()).single;
      expect(transfer.id, income.id);
      expect(transfer.type, TransactionType.transfer);
      expect(transfer.categoryID, isNull);
      expect(transfer.accountID, coins);
      expect(transfer.receivingAccountID, bank);
      expect(await balanceOf(coins), 90);
      expect(await balanceOf(bank), 5000);

      expect(await union.undo(join), isTrue);
      expect((await savedTransactions()).single, income);
      // Its money is in the app, so the order alone would repeat it
      expect((await orderRow()).status, 'duplicate');
      expect((await bankRows()).single.createdTransactionId, income.id);
    },
  );

  test('only links the money of a sale that was already confirmed', () async {
    final capture = catchUpCapture();
    await captureP2pOrder(capture, 'O1', at: orderTime);
    await confirmAll();
    final transfer = (await savedTransactions()).single;
    await captureBankIncome(capture, '100000000001', at: bankTime);

    final row = (await bankRows()).single;
    // It looks like what is already saved
    expect(row.status, 'duplicate');
    final candidates = await union.candidatesFor(row);
    expect(candidates, hasLength(1));

    final join = await unite(candidates.single);

    final after = (await savedTransactions()).single;
    expect(after.id, transfer.id);
    expect(after.value, transfer.value);
    expect(after.valueInDestiny, transfer.valueInDestiny);
    expect((await bankRows()).single.createdTransactionId, transfer.id);
    expect(await balanceOf(coins), 90);
    expect(await balanceOf(bank), 5000);

    expect(await union.undo(join), isTrue);
    expect((await savedTransactions()).single, transfer);
    expect((await bankRows()).single.status, 'duplicate');
  });

  test(
    'the payment of a purchase already confirmed is a possible duplicate',
    () async {
      final capture = catchUpCapture();
      await captureP2pOrder(capture, 'O2', at: orderTime, isSale: false);
      await confirmAll();
      await captureBankPayment(capture, '200000000002', at: bankTime);

      final row = (await bankRows()).single;
      expect(row.status, 'duplicate');
      await unite((await union.candidatesFor(row)).single);

      expect(await savedTransactions(), hasLength(1));
    },
  );

  test('offers the message read for another account of the bank', () async {
    await addAccount('BDV Nomina', currency: 'VES');
    final capture = catchUpCapture();
    await captureP2pOrder(capture, 'O1', at: orderTime);
    // Where the user knows that the money arrived
    await db.customStatement(
      "UPDATE pendingImports SET receivingAccountId = 'BDV Nomina', "
      'valueInDestiny = 5000',
    );
    await confirmAll();
    final transfer = (await savedTransactions()).single;
    await captureBankIncome(capture, '100000000001', at: bankTime);
    final row = (await bankRows()).single;
    expect(row.accountId, bank);

    final candidate = (await union.candidatesFor(row)).single;
    final batch = BatchReview.instance;
    expect((await batch.plan([row.id])).skipped, {SkipReason.p2p: 1});
    await unite(candidate);

    final after = (await savedTransactions()).single;
    expect(after.receivingAccountID, transfer.receivingAccountID);
    expect(await balanceOf('BDV Nomina'), 5000);
    expect(await balanceOf(bank), 0);
  });

  test('turns a sale that was saved as an expense into the transfer', () async {
    // As the older versions proposed the sales
    final order = await addCaptured(
      amount: 10,
      account: coins,
      currency: 'USD',
      sender: 'binance:c2c_p2p',
      channel: CaptureChannel.api,
      ref: 'O1',
      raw:
          '{"tradeType":"SELL","asset":"USDT","fiat":"VES","amount":"10",'
          '"totalPrice":"5000"}',
      date: orderTime,
    );
    await confirmAs(order, account: coins);
    final expense = (await savedTransactions()).single;
    await captureBankIncome(catchUpCapture(), '100000000001', at: bankTime);

    final candidates = await union.candidatesFor((await bankRows()).single);
    expect(candidates.single.saved, expense);
    await unite(candidates.single);

    final transfer = (await savedTransactions()).single;
    expect(transfer.id, expense.id);
    expect(transfer.type, TransactionType.transfer);
    expect(transfer.value, 10);
    expect(transfer.valueInDestiny, 5000);
    expect(await balanceOf(coins), 90);
    expect(await balanceOf(bank), 5000);
  });

  test('unites a purchase with the payment to the seller', () async {
    await db.customStatement(
      "UPDATE accounts SET iniValue = 8000 WHERE id = '$bank'",
    );
    final capture = catchUpCapture();
    await captureBankPayment(capture, '200000000002', at: bankTime);
    expect((await bankRows()).single.type, 'E');
    await captureP2pOrder(capture, 'O2', at: orderTime, isSale: false);

    final candidates = await union.candidatesFor(await orderRow());
    expect(candidates, hasLength(1));
    await unite(candidates.single);

    final transfer = (await savedTransactions()).single;
    expect(transfer.accountID, bank);
    expect(transfer.receivingAccountID, coins);
    expect(transfer.value, 5000);
    expect(transfer.valueInDestiny, 10);
    expect(await balanceOf(coins), 110);
    expect(await balanceOf(bank), 3000);
  });

  test('uses the transfer written by hand instead of adding another', () async {
    await addTransaction(
      'hand',
      10,
      account: coins,
      to: bank,
      valueInDestiny: 5000,
      date: bankTime,
    );
    await captureP2pOrder(catchUpCapture(), 'O1', at: orderTime);

    final row = await orderRow();
    expect(row.status, 'duplicate');
    final candidates = await union.candidatesFor(row);
    expect(candidates, hasLength(1));
    await unite(candidates.single);

    expect((await savedTransactions()).single.id, 'hand');
    expect((await orderRow()).createdTransactionId, 'hand');
    expect(await balanceOf(coins), 90);
    expect(await balanceOf(bank), 5000);
  });

  test('does not offer a transfer written by hand of other coins', () async {
    await addAccount('Cash', iniValue: 1000);
    // Other dollars for the same bolivars: the order would not leave Binance
    await addTransaction(
      'other',
      100,
      account: 'Cash',
      to: bank,
      valueInDestiny: 5000,
      date: bankTime,
    );

    await captureP2pOrder(catchUpCapture(), 'O1', at: orderTime);

    expect(await union.candidatesFor(await orderRow()), isEmpty);
  });

  test('offers it when only the commission is between them', () async {
    await addTransaction(
      'hand',
      10.05,
      account: coins,
      to: bank,
      valueInDestiny: 5000,
      date: bankTime,
    );

    await captureP2pOrder(catchUpCapture(), 'O1', at: orderTime);

    expect(await union.candidatesFor(await orderRow()), hasLength(1));
  });

  test(
    'offers every movement that can be, and uses only the chosen one',
    () async {
      final capture = catchUpCapture();
      await captureP2pOrder(capture, 'O1', at: orderTime);
      await captureBankIncome(capture, '100000000001', at: bankTime);
      await captureBankIncome(
        capture,
        '100000000002',
        at: bankTime.add(const Duration(minutes: 6)),
        phone: '0412-0000003',
      );

      final candidates = await union.candidatesFor(await orderRow());
      expect(candidates, hasLength(2));
      final chosen = candidates.first.bankProposal!;

      await unite(candidates.first);

      expect(await savedTransactions(), hasLength(1));
      final other = (await bankRows()).singleWhere((p) => p.id != chosen.id);
      expect(other.status, isNot('confirmed'));
      // The order already has its money
      expect(await union.candidatesFor(other), isEmpty);
    },
  );

  test('proposes the bank account that was learned for that money', () async {
    await addAccount('BDV Nomina', currency: 'VES');
    final capture = catchUpCapture();
    // Twice before, the money of that phone went to the other account
    for (final ref in ['100000000001', '100000000002']) {
      await captureBankIncome(
        capture,
        ref,
        at: bankTime.subtract(const Duration(days: 3)),
        amount: 700,
      );
      await confirmAs(
        (await bankRows()).firstWhere((p) => p.bankRef == ref),
        account: 'BDV Nomina',
      );
    }
    await captureP2pOrder(capture, 'O1', at: orderTime);
    await captureBankIncome(capture, '100000000003', at: bankTime);

    final candidate = (await union.candidatesFor(await orderRow())).single;

    expect((await union.accountsFor(candidate)).bank, 'BDV Nomina');
  });

  test('unites a second sale of the same amount as well', () async {
    const hour = Duration(hours: 1);
    final capture = catchUpCapture();
    await captureP2pOrder(capture, 'O1', at: orderTime.subtract(hour));
    await captureBankIncome(
      capture,
      '100000000001',
      at: bankTime.subtract(hour),
    );
    await unite((await union.candidatesFor((await bankRows()).single)).single);

    await captureP2pOrder(capture, 'O2', at: orderTime);
    await captureBankIncome(capture, '100000000002', at: bankTime);
    // Another reference: not the one that is already in the first transfer
    final message = (await bankRows()).singleWhere(
      (p) => p.bankRef == '100000000002',
    );
    expect(message.status, 'pending');
    final second = (await proposals()).singleWhere((p) => p.bankRef == 'O2');
    await unite((await union.candidatesFor(second)).single);

    expect(await savedTransactions(), hasLength(2));
    expect(await balanceOf(coins), 80);
    expect(await balanceOf(bank), 10000);
  });

  test('does not offer another amount, time or direction', () async {
    final capture = catchUpCapture();
    await captureP2pOrder(capture, 'O1', at: orderTime);
    await captureBankIncome(
      capture,
      '100000000001',
      at: bankTime,
      amount: 4999,
    );
    await captureBankIncome(
      capture,
      '100000000002',
      at: orderTime.subtract(const Duration(hours: 2)),
    );
    await captureBankPayment(capture, '200000000002', at: bankTime);

    expect(await union.candidatesFor(await orderRow()), isEmpty);
    for (final row in await bankRows()) {
      expect(await union.candidatesFor(row), isEmpty);
    }
  });

  test('keeps the commission in the notes, not in the amounts', () async {
    await captureP2pOrder(
      catchUpCapture(),
      'O1',
      at: orderTime,
      commission: 0.05,
    );
    await confirmAll();

    final transfer = (await savedTransactions()).single;
    expect(transfer.value, 10);
    expect(transfer.notes, contains('comision=0.05 USDT'));
  });

  test(
    'does not change the balance that Binance had already counted',
    () async {
      await BinanceSyncState(db).setBalanceDate(coins, DateTime.now());
      final capture = catchUpCapture();
      await captureP2pOrder(capture, 'O1', at: orderTime);
      await captureBankIncome(capture, '100000000001', at: bankTime);

      final join = await unite(
        (await union.candidatesFor(await orderRow())).single,
      );

      expect(await balanceOf(coins), 100);
      expect(await balanceOf(bank), 5000);

      await union.undo(join);
      expect(await balanceOf(coins), 100);
      expect(await balanceOf(bank), 0);
    },
  );

  test('the next captures do not add the movements again', () async {
    final capture = catchUpCapture();
    final order = orderTime;
    final money = bankTime;
    await captureP2pOrder(capture, 'O1', at: order);
    await captureBankIncome(capture, '100000000001', at: money);
    await unite((await union.candidatesFor(await orderRow())).single);

    await captureP2pOrder(capture, 'O1', at: order);
    await captureBankIncome(capture, '100000000001', at: money);

    expect(await proposals(), hasLength(2));
    expect(await savedTransactions(), hasLength(1));
  });

  test(
    'keeps a single row for an order that an older version proposed',
    () async {
      await addCaptured(
        amount: 10,
        account: coins,
        currency: 'USD',
        sender: 'binance:c2c_p2p',
        channel: CaptureChannel.api,
        ref: 'O1',
        date: orderTime,
      );

      await captureP2pOrder(catchUpCapture(), 'O1', at: orderTime);

      expect(await proposals(), hasLength(1));
    },
  );

  test('does not unite what changed after being offered', () async {
    final capture = catchUpCapture();
    await captureP2pOrder(capture, 'O1', at: orderTime);
    await captureBankIncome(capture, '100000000001', at: bankTime);
    final candidate = (await union.candidatesFor(await orderRow())).single;
    await BatchReview.instance.discard([candidate.bankProposal!.id]);

    final join = await union.join(
      candidate,
      cryptoAccountId: coins,
      bankAccountId: bank,
    );

    expect(join, isNull);
    expect(await savedTransactions(), isEmpty);
    expect(
      (await orderRow()).status,
      TransactionProposalStatus.pending.dbValue,
    );
  });

  test('does not undo over a later change', () async {
    final capture = catchUpCapture();
    await captureP2pOrder(capture, 'O1', at: orderTime);
    await captureBankIncome(capture, '100000000001', at: bankTime);
    final join = await unite(
      (await union.candidatesFor(await orderRow())).single,
    );
    await TransactionService.instance.updateTransaction(
      join.transfer.copyWith(title: const Value('Mine')),
    );

    expect(await union.undo(join), isFalse);
    expect((await savedTransactions()).single.title, 'Mine');
  });

  group('money that is already saved is never added again', () {
    Future<PendingImportInDB> sms() async =>
        (await bankRows()).singleWhere((p) => p.channel == 'sms');

    test('from the other message of the payment', () async {
      await addAccount('BDV Nomina', currency: 'VES');
      final capture = catchUpCapture();
      await captureBankNotice(capture, '200000000001', at: bankTime);
      await confirmAs((await bankRows()).single, account: 'BDV Nomina');
      final income = (await savedTransactions()).single;
      await captureBankIncome(capture, '100000000001', at: bankTime);
      await captureP2pOrder(capture, 'O1', at: orderTime);

      final fromSms = await union.candidatesFor(await sms());
      final fromOrder = await union.candidatesFor(await orderRow());
      for (final candidates in [fromSms, fromOrder]) {
        expect(candidates.single.saved, income);
        expect(candidates.single.bankProposal?.bankRef, '100000000001');
      }

      final join = await unite(fromSms.single);

      final transfer = (await savedTransactions()).single;
      expect(transfer.id, income.id);
      expect(transfer.receivingAccountID, 'BDV Nomina');
      expect(await balanceOf('BDV Nomina'), 5000);
      expect(await balanceOf(bank), 0);
      expect(await balanceOf(coins), 90);
      expect((await sms()).createdTransactionId, income.id);

      expect(await union.undo(join), isTrue);
      expect((await savedTransactions()).single, income);
      expect((await sms()).status, 'duplicate');
    });

    test('written by hand', () async {
      await addTransaction('hand', 5000, account: bank, date: bankTime);
      final capture = catchUpCapture();
      await captureBankIncome(capture, '100000000001', at: bankTime);
      await captureP2pOrder(capture, 'O1', at: orderTime);

      final candidate = (await union.candidatesFor(await sms())).single;
      expect(candidate.saved?.id, 'hand');
      await unite(candidate);

      expect((await savedTransactions()).single.id, 'hand');
      expect(await balanceOf(bank), 5000);
    });

    test('nor offered when what has it can not become the transfer', () async {
      // Too early to be of this order, but it may be what the message tells
      await addTransaction(
        'hand',
        5000,
        account: bank,
        date: orderTime.subtract(const Duration(hours: 2)),
      );
      final capture = catchUpCapture();
      await captureBankIncome(capture, '100000000001', at: bankTime);
      await captureP2pOrder(capture, 'O1', at: orderTime);

      expect(await union.candidatesFor(await sms()), isEmpty);
      expect(await union.candidatesFor(await orderRow()), isEmpty);
    });

    test('nor turning the expense of an older version', () async {
      final order = await addCaptured(
        amount: 10,
        account: coins,
        currency: 'USD',
        sender: 'binance:c2c_p2p',
        channel: CaptureChannel.api,
        ref: 'O1',
        raw:
            '{"tradeType":"SELL","asset":"USDT","fiat":"VES","amount":"10",'
            '"totalPrice":"5000"}',
        date: orderTime,
      );
      await confirmAs(order, account: coins);
      await addTransaction('hand', 5000, account: bank, date: bankTime);
      await captureBankIncome(catchUpCapture(), '100000000001', at: bankTime);

      expect(await union.candidatesFor(await sms()), isEmpty);
    });
  });

  test('the batch leaves what can be united for the user', () async {
    final capture = catchUpCapture();
    await captureP2pOrder(capture, 'O1', at: orderTime);
    await captureBankIncome(capture, '100000000001', at: bankTime);

    final batch = BatchReview.instance;
    final plan = await batch.plan([for (final p in await proposals()) p.id]);

    expect(plan.ready, isEmpty);
    expect(plan.skipped, {SkipReason.p2p: 2});
  });

  test('does not offer what is saved in a hidden account', () async {
    await HiddenModeService.instance.init(); // Off: nothing is hidden
    await addAccount('savings', currency: 'VES', type: AccountType.saving);
    await addTransaction(
      'hand',
      10,
      account: coins,
      to: 'savings',
      valueInDestiny: 5000,
      date: bankTime,
    );
    await captureP2pOrder(catchUpCapture(), 'O1', at: orderTime);
    final order = await orderRow();
    expect(await union.candidatesFor(order), hasLength(1));

    await enableHiddenMode();
    addTearDown(() => HiddenModeService.instance.disableHiddenMode('123456'));

    expect(await union.candidatesFor(order), isEmpty);
  });
}
