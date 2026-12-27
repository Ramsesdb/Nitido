import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/services/auto_import/binance/binance_sync_state.dart';
import 'package:nitido/core/services/auto_import/review/batch_review.dart';

import '../support/app_database.dart';
import 'support/catch_up.dart';
import 'support/fake_binance.dart';

const bank = 'Banco de Venezuela';
const coins = 'Binance';

/// The balance that the user writes when they create an account already has
/// what moved before: the batch does not add it again.
void main() {
  useCatchUpDatabase();

  final opened = DateTime(2024, 5, 20, 15);

  Future<BatchPlan> planAll() async =>
      BatchReview.instance.plan([for (final p in await proposals()) p.id]);

  setUp(() => addRate(500, date: DateTime(2020)));

  Future<void> addBank(DateTime date) =>
      addAccount(bank, currency: 'VES', iniValue: 10000, date: date);

  test('the messages of before an account are left for review', () async {
    await addBank(opened);
    final capture = catchUpCapture();
    for (final (ref, at, amount) in [
      ('000000000001', DateTime(2024, 5, 16, 10), 2000.0),
      // The same day, but before the account was created
      ('000000000002', DateTime(2024, 5, 20, 9), 300.0),
      ('000000000003', DateTime(2024, 5, 20, 16), 40.0),
    ]) {
      await captureBankIncome(capture, ref, at: at, amount: amount);
    }
    await db.customUpdate(
      "UPDATE pendingImports SET proposedCategoryId = 'category'",
    );

    final plan = await planAll();
    expect(plan.skipped, {SkipReason.beforeOpening: 2});
    await BatchReview.instance.confirm(plan.ready);
    expect(await balanceOf(bank), 10040);
  });

  test('a P2P sale of before is not added to the bank', () async {
    // Created today, with the money of the sale already in the balance
    await addBank(DateTime.now());
    await addAccount(coins, date: DateTime.now());
    final binance = FakeBinance()..spotUsdt = 90;
    FakeBinance.addP2p(
      binance.p2p,
      'O1',
      DateTime.now().subtract(const Duration(days: 5)),
      amount: '10',
    );
    final source = await binance.createSource(db);
    source.onEvent = catchUpCapture().handleEvent;
    await source.poll();

    final plan = await planAll();
    expect(plan.skipped, {SkipReason.beforeOpening: 1});
    expect(await balanceOf(coins), 90);
    expect(await balanceOf(bank), 10000);
  });

  test('also on the side of Binance, unless its balance counted it', () async {
    await addAccount(coins, iniValue: 90, date: opened);
    await addCaptured(
      amount: 10,
      account: coins,
      ref: 'P1',
      sender: 'binance:pay',
      channel: CaptureChannel.api,
      raw: '{}',
      date: opened.subtract(const Duration(days: 4)),
    );
    // A balance written by the user
    expect((await planAll()).skipped, {SkipReason.beforeOpening: 1});

    // And one that follows Binance, which takes the payment into account
    await BinanceSyncState(db).setBalanceDate(coins, DateTime.now());
    final plan = await planAll();
    await BatchReview.instance.confirm(plan.ready);
    expect(await savedTransactions(), hasLength(1));
    expect(await balanceOf(coins), 90);
  });
}
