import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/database/backup/csv_import_service.dart';
import 'package:nitido/core/database/services/account/balance_correction_service.dart';
import 'package:nitido/core/services/auto_import/review/batch_review.dart';
import 'package:nitido/core/services/auto_import/review/p2p_union.dart';

import '../support/app_database.dart';
import '../support/memory_cloud.dart';
import 'support/catch_up.dart';

/// What arrives later of before a balance correction is already in it, however
/// it arrives.
void main() {
  useCatchUpDatabase();

  const bank = 'Banco de Venezuela';
  const coins = 'Binance';

  DateTime ago(Duration time) => DateTime.now().subtract(time);

  Future<void> correct(String account, double balance, Duration time) =>
      BalanceCorrectionService.instance.add(account, balance, date: ago(time));

  setUp(() async {
    await addAccount(coins, iniValue: 100);
    await addAccount(bank, currency: 'VES');
    await addRate(500, date: DateTime(2020));
  });

  /// Unites the message of the bank with the P2P order.
  Future<P2pJoin> uniteTheBankMessage() async {
    final bankRow = (await proposals()).singleWhere(
      (p) => p.sender != 'binance:c2c_p2p',
    );
    final candidate = (await P2pUnion.instance.candidatesFor(bankRow)).single;
    final accounts = await P2pUnion.instance.accountsFor(candidate);
    return (await P2pUnion.instance.join(
      candidate,
      cryptoAccountId: accounts.crypto!,
      bankAccountId: accounts.bank!,
    ))!;
  }

  test('a captured movement confirmed later', () async {
    await correct(bank, 1000, const Duration(hours: 1));
    final older = await addCaptured(
      currency: 'VES',
      account: bank,
      date: ago(const Duration(days: 40)),
    );
    final newer = await addCaptured(
      amount: 30,
      currency: 'VES',
      account: bank,
      date: ago(const Duration(minutes: 5)),
    );

    await confirmAs(older, account: bank);
    expect(await balanceOf(bank), 1000);
    await confirmAs(newer, account: bank);
    expect(await balanceOf(bank), 970);
  });

  test('a batch', () async {
    await correct(bank, 1000, const Duration(hours: 1));
    final ids = [
      for (final (amount, time) in [
        (25.0, const Duration(days: 40)),
        (30.0, const Duration(days: 3)),
        (10.0, const Duration(minutes: 5)),
      ])
        (await addCaptured(
          amount: amount,
          currency: 'VES',
          account: bank,
          date: ago(time),
        )).id,
    ];

    final plan = await BatchReview.instance.plan(ids);
    expect(plan.ready, hasLength(3));
    // Said before saving them
    expect(plan.included, 2);
    await BatchReview.instance.confirm(plan.ready);

    expect(await balanceOf(bank), 990);
  });

  for (final isCoinsCorrected in [true, false]) {
    test('a P2P sale united, coins corrected: $isCoinsCorrected', () async {
      final capture = catchUpCapture();
      await captureP2pOrder(capture, 'O1', at: ago(const Duration(hours: 2)));
      await captureBankIncome(
        capture,
        '100000000001',
        at: ago(const Duration(hours: 1)),
      );
      // The balances that the user checked after the sale
      await correct(bank, 5000, const Duration(minutes: 10));
      if (isCoinsCorrected) {
        await correct(coins, 90, const Duration(minutes: 10));
      }

      await uniteTheBankMessage();

      expect(await balanceOf(bank), 5000);
      expect(await balanceOf(coins), 90);
    });
  }

  // The transfer must not take either side out of the correction that has it
  for (final isOrderConfirmed in [false, true]) {
    test('a P2P sale corrected before its payment, '
        'order confirmed: $isOrderConfirmed', () async {
      final capture = catchUpCapture();
      await captureP2pOrder(capture, 'O1', at: ago(const Duration(hours: 3)));
      if (isOrderConfirmed) {
        final plan = await BatchReview.instance.plan([
          (await proposals()).single.id,
        ]);
        await BatchReview.instance.confirm(plan.ready);
        expect(await balanceOf(coins), 90);
      }
      // What Binance shows after the sale
      await correct(coins, 90, const Duration(hours: 2));
      await captureBankIncome(
        capture,
        '100000000001',
        at: ago(const Duration(hours: 1)),
      );
      await uniteTheBankMessage();

      expect(await balanceOf(coins), 90);
      expect(await balanceOf(bank), 5000);
    });
  }

  // The message of the bank tells when its money moved, not the order: the
  // balance was checked between both
  for (final isPaidFirst in [false, true]) {
    test('a P2P sale confirmed and united with a message '
        '${isPaidFirst ? 'older' : 'newer'} than the order', () async {
      final capture = catchUpCapture();
      await captureP2pOrder(capture, 'O1', at: ago(const Duration(hours: 3)));
      final plan = await BatchReview.instance.plan([
        (await proposals()).single.id,
      ]);
      await BatchReview.instance.confirm(plan.ready);
      // Before or after the Bs. 5000 arrived
      await correct(
        bank,
        isPaidFirst ? 5000 : 0,
        Duration(minutes: isPaidFirst ? 195 : 120),
      );
      await captureBankIncome(
        capture,
        '100000000001',
        at: ago(Duration(minutes: isPaidFirst ? 210 : 60)),
      );
      final before = await balanceOf(bank);

      final join = await uniteTheBankMessage();

      expect(await balanceOf(bank), 5000);
      expect(await balanceOf(coins), 90);

      expect(await P2pUnion.instance.undo(join), isTrue);
      expect(await balanceOf(bank), before);
      expect(await balanceOf(coins), 90);
    });
  }

  // No date of the transfer serves both accounts
  for (final isSale in [true, false]) {
    test('a P2P ${isSale ? 'sale' : 'purchase'} with both balances corrected '
        'before its payment', () async {
      final capture = catchUpCapture();
      await captureP2pOrder(
        capture,
        'O1',
        at: ago(const Duration(hours: 3)),
        isSale: isSale,
      );
      final coinsAfter = isSale ? 90.0 : 110.0;
      await correct(coins, coinsAfter, const Duration(hours: 2));
      await correct(bank, 6000, const Duration(minutes: 90));
      final paid = ago(const Duration(hours: 1));
      isSale
          ? await captureBankIncome(capture, '100000000001', at: paid)
          : await captureBankPayment(capture, '100000000001', at: paid);
      final join = await uniteTheBankMessage();

      expect(await balanceOf(coins), coinsAfter);
      expect(await balanceOf(bank), isSale ? 11000 : 1000);

      expect(await P2pUnion.instance.undo(join), isTrue);
      expect(await balanceOf(coins), coinsAfter);
      expect(await balanceOf(bank), 6000);
      final corrections = await db.select(db.balanceCorrections).get();
      expect(
        corrections.map((c) => c.balance),
        unorderedEquals([coinsAfter, 6000]),
      );
    });
  }

  test('a CSV file', () async {
    await correct(bank, 1000, const Duration(hours: 1));
    final format = DateFormat('yyyy-MM-dd HH:mm');
    final rows = await BackupDatabaseService().processCsv(
      'Date,Amount,Account\n'
      '${format.format(ago(const Duration(days: 40)))},-25,$bank\n'
      '${format.format(ago(const Duration(minutes: 5)))},-10,$bank\n',
    );

    final result = await CsvImportService().importRows(
      rows,
      columns: CsvColumns.fromHeaders(rows.first),
      decimalSeparator: '.',
      dateFormat: 'yyyy-MM-dd HH:mm',
      defaultCategory: await (db.select(
        db.categories,
      )..where((c) => c.id.equals('category'))).getSingle(),
    );

    expect(result.imported, 2);
    expect(await balanceOf(bank), 990);
  });

  test('the download of another phone', () async {
    final cloud = MemoryCloud();
    final main = await Device.main(cloud);
    await correct(bank, 1000, const Duration(hours: 1));
    await main.sync.syncNow();
    final other = await Device.create(cloud);
    addTearDown(other.close);
    await other.sync.syncNow();

    for (final (id, value, time) in [
      ('before', -30.0, const Duration(days: 2)),
      ('after', -5.0, const Duration(minutes: 5)),
    ]) {
      await other.addTransaction(
        id,
        value,
        bank,
        category: 'category',
        change: (t) => t.copyWith(date: ago(time)),
      );
    }
    await other.sync.syncNow();
    await main.sync.syncNow();

    expect(
      (await savedTransactions()).map((t) => t.id),
      unorderedEquals(['before', 'after']),
    );
    expect(await balanceOf(bank), 995);
  });
}
