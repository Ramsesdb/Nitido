import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/auto_import/raw_capture_event.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/services/auto_import/binance/binance_sync_state.dart';
import 'package:nitido/core/services/auto_import/profiles/binance_api_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_binance.dart';
import 'support/pipeline.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Pipeline p;
  late FakeBinance binance;
  final now = DateTime.now();

  setUp(() async {
    p = await Pipeline.create();
    binance = FakeBinance();
  });

  /// The app is opened and reads Binance once.
  Future<Object?> sync(Pipeline pipeline) async {
    final source = await binance.createSource(pipeline.db);
    await pipeline.orchestrator.clearSources();
    await pipeline.orchestrator.registerSource(source);
    return source.poll();
  }

  Future<List<String?>> refs(Pipeline pipeline) async =>
      [for (final row in await pipeline.rows()) row.bankRef]..sort();

  test('an order that finishes after a newer one is not lost', () async {
    FakeBinance.addP2p(
      binance.p2p,
      'A',
      now.subtract(const Duration(days: 9)),
      status: 'BUYER_PAYED',
    );
    FakeBinance.addP2p(
      binance.p2p,
      'B',
      now.subtract(const Duration(minutes: 40)),
    );
    expect(await sync(p), isNull);
    expect(await refs(p), ['B']);

    binance.p2p.first['orderStatus'] = 'COMPLETED';
    await sync(p);
    expect(await refs(p), ['A', 'B']);
  });

  test('an order that never finishes does not hold everything', () async {
    FakeBinance.addP2p(
      binance.p2p,
      'A',
      now.subtract(const Duration(days: 29)),
      status: 'IN_APPEAL',
    );
    await sync(p);
    final state = BinanceSyncState(p.db);
    final cursor = await state.getCursor('binance:c2c_p2p');
    expect(cursor!.isBefore(now.subtract(const Duration(days: 28))), isTrue);

    // Two days later
    binance.p2p.single['createTime'] = now
        .subtract(const Duration(days: 31))
        .millisecondsSinceEpoch;
    await sync(p);
    expect((await state.getCursor('binance:c2c_p2p'))!.isBefore(now), isFalse);
  });

  test('movements that could not be saved are asked for again', () async {
    for (var i = 1; i <= 3; i++) {
      FakeBinance.addP2p(
        binance.p2p,
        'O$i',
        now.subtract(Duration(days: 8 * i)),
      );
    }
    await p.db.customStatement(
      'CREATE TRIGGER fail BEFORE INSERT ON pendingImports '
      "BEGIN SELECT RAISE(ABORT, 'disk full'); END",
    );
    await sync(p);
    expect(await refs(p), isEmpty);

    await p.db.customStatement('DROP TRIGGER fail');
    await sync(p);
    expect(await refs(p), ['O1', 'O2', 'O3']);
  });

  test(
    'a restored database gets the movements that it does not have',
    () async {
      for (var i = 1; i <= 3; i++) {
        FakeBinance.addP2p(
          binance.p2p,
          'O$i',
          now.subtract(Duration(days: 8 * i)),
        );
      }
      await sync(p);
      await sync(p);
      expect(await refs(p), ['O1', 'O2', 'O3']);

      final restored = await Pipeline.create();
      await sync(restored);
      expect(await refs(restored), ['O1', 'O2', 'O3']);
    },
  );

  test(
    'a long time without opening the app is read in short periods',
    () async {
      await BinanceSyncState(
        p.db,
      ).setCursor('binance:c2c_p2p', now.subtract(const Duration(days: 100)));
      for (final days in [95, 60, 25, 1]) {
        FakeBinance.addP2p(
          binance.p2p,
          'D$days',
          now.subtract(Duration(days: days)),
        );
      }
      await sync(p);
      expect(await refs(p), ['D1', 'D25', 'D60', 'D95']);

      for (final request in binance.requestsTo('c2c')) {
        final query = request.queryParameters;
        final period = Duration(
          milliseconds:
              int.parse(query['endTimestamp']!) -
              int.parse(query['startTimestamp']!),
        );
        expect(period, lessThanOrEqualTo(const Duration(days: 30)));
      }
    },
  );

  group(
    'after updating from a version with the cursors in the preferences',
    () {
      void setOld(Map<String, int> daysAgo) =>
          SharedPreferences.setMockInitialValues({
            for (final MapEntry(:key, :value) in daysAgo.entries)
              'binance_lastsync_$key': now
                  .subtract(Duration(days: value))
                  .millisecondsSinceEpoch,
          });

      test('nothing is skipped', () async {
        setOld({'c2c': 90});
        for (final days in [60, 5]) {
          FakeBinance.addP2p(
            binance.p2p,
            'D$days',
            now.subtract(Duration(days: days)),
          );
        }
        // It never had an old cursor, since it was not read right
        binance.pay.add({
          'transactionId': 'PAY60',
          'transactionTime': now
              .subtract(const Duration(days: 60))
              .millisecondsSinceEpoch,
          'amount': '7',
          'currency': 'USDT',
        });
        expect(await sync(p), isNull);
        expect(await refs(p), ['D5', 'D60', 'PAY60']);
      });

      test('a list that fails continues later from the old cursor', () async {
        setOld({'c2c': 90});
        FakeBinance.addP2p(
          binance.p2p,
          'D60',
          now.subtract(const Duration(days: 60)),
        );
        binance
          ..oldestP2p = now
          ..refusedStatus = 503;
        expect(await sync(p), isNotNull);
        // The balance forgets the old cursors as soon as it is saved
        await (await SharedPreferences.getInstance()).clear();

        binance.oldestP2p = null;
        await sync(p);
        expect(await refs(p), ['D60']);
      });

      test('a recent cursor still reads the last month', () async {
        setOld({'c2c': 1});
        FakeBinance.addP2p(
          binance.p2p,
          'D20',
          now.subtract(const Duration(days: 20)),
        );
        await sync(p);
        expect(await refs(p), ['D20']);
      });
    },
  );

  test('periods that Binance refuses do not stop the later ones', () async {
    final state = BinanceSyncState(p.db);
    final start = now.subtract(const Duration(days: 200));
    await state.setCursor('binance:c2c_p2p', start);
    FakeBinance.addP2p(
      binance.p2p,
      'D5',
      now.subtract(const Duration(days: 5)),
    );

    // An error of the server is not a refusal
    binance
      ..oldestP2p = now.subtract(const Duration(days: 100))
      ..refusedStatus = 503;
    expect(await sync(p), isNotNull);
    expect(
      (await state.getCursor('binance:c2c_p2p'))!.millisecondsSinceEpoch,
      start.millisecondsSinceEpoch,
    );

    binance.refusedStatus = 400;
    // The user is told once
    expect(await sync(p), isNotNull);
    expect(await refs(p), ['D5']);
    expect(await sync(p), isNull);
  });

  test('nothing is skipped while its profile is off', () async {
    appStateSettings[SettingKey.binanceApiProfileEnabled] = '0';
    FakeBinance.addP2p(
      binance.p2p,
      'OLD',
      now.subtract(const Duration(days: 20)),
    );
    await sync(p);
    expect(await refs(p), isEmpty);

    appStateSettings[SettingKey.binanceApiProfileEnabled] = '1';
    await sync(p);
    expect(await refs(p), ['OLD']);
  });

  test('every page is read', () async {
    for (var i = 0; i < 230; i++) {
      FakeBinance.addP2p(
        binance.p2p,
        'P$i',
        now.subtract(Duration(minutes: i + 1)),
        amount: '${i + 1}',
      );
      // Without pages, only shorter periods
      binance.pay.add({
        'transactionId': 'Q$i',
        'transactionTime': now
            .subtract(Duration(minutes: i + 1))
            .millisecondsSinceEpoch,
        'amount': '${i + 1000}',
        'currency': 'USDT',
      });
    }
    await sync(p);
    expect(await p.rows(), hasLength(460));
  });

  test('a poll does not start while another one is running', () async {
    binance.gate = Completer();
    final source = await binance.createSource(p.db);
    final first = source.poll();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final second = source.poll();
    binance.gate!.complete();
    await Future.wait([first, second]);

    expect(binance.requestsTo('c2c'), hasLength(1));

    await source.poll();
    expect(binance.requestsTo('c2c'), hasLength(2));
  });

  group('schedule', () {
    /// How many times the P2P orders are asked for after [elapsed].
    int polls() => binance.requestsTo('c2c').length;

    testWidgets('it reads at the start and every 15 minutes', (tester) async {
      final source = (await tester.runAsync(() => binance.createSource(p.db)))!;
      Future<void> advance(Duration time) async {
        await tester.pump(time);
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)),
        );
        await tester.pump();
      }

      await source.start();
      // The app comes back many times
      await source.start();
      await advance(const Duration(seconds: 6));
      final atStart = polls();
      await advance(const Duration(minutes: 15));
      final later = polls();

      // It is not visible
      source.pause();
      await advance(const Duration(hours: 2));
      final hidden = polls();

      await source.start();
      await source.stop();
      await advance(const Duration(hours: 2));
      expect((atStart, later, hidden, polls()), (1, 2, 2, 2));
    });

    testWidgets('it waits more and more if Binance fails', (tester) async {
      final source = (await tester.runAsync(() => binance.createSource(p.db)))!;
      binance
        ..oldestP2p = DateTime(2100)
        ..refusedStatus = 500;
      Future<void> advance(Duration time) async {
        await tester.pump(time);
        for (var i = 0; i < 5; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 60)),
          );
          await tester.pump(const Duration(milliseconds: 1));
        }
      }

      await source.start();
      await advance(const Duration(seconds: 6));
      final counts = [polls()];
      // 1, 2 and 4 minutes
      for (final minutes in [1, 1, 1, 2, 2]) {
        await advance(Duration(minutes: minutes));
        counts.add(polls());
      }
      await source.stop();
      expect(counts, [1, 2, 2, 3, 3, 4]);
    });
  });

  group('payloads', () {
    Future<List<RawCaptureEvent>> read() async {
      final events = <RawCaptureEvent>[];
      final source = await binance.createSource(p.db);
      source.onEvent = (event) async {
        events.add(event);
        return true;
      };
      await source.poll();
      return events;
    }

    test('withdrawals have their date as a text in UTC', () async {
      binance.withdrawals.add({
        'id': 'wdr_001',
        'amount': '50.00',
        'transactionFee': '1',
        'coin': 'USDT',
        'status': 6,
        'address': 'TDestination',
        'txId': '0xhash',
        'applyTime': '2025-04-05 12:00:00',
      });
      final event = (await read()).single;
      final date = DateTime.utc(2025, 4, 5, 12);
      expect(event.receivedAt.isAtSameMomentAs(date), isTrue);

      final proposal = await BinanceApiProfile().tryParse(
        event,
        accountId: 'a',
      );
      expect(proposal!.date.isAtSameMomentAs(date), isTrue);
      expect(proposal.type, TransactionType.expense);
    });

    test('Binance Pay has the direction in the sign of the amount', () async {
      final date = DateTime.fromMillisecondsSinceEpoch(
        now.subtract(const Duration(hours: 1)).millisecondsSinceEpoch,
      );
      for (final amount in ['25', '-10', '0']) {
        binance.pay.add({
          'orderType': 'C2C',
          'transactionId': 'M_$amount',
          'transactionTime': date.millisecondsSinceEpoch,
          'amount': amount,
          'currency': 'USDT',
          'payerInfo': {'name': 'Payer'},
          'receiverInfo': {'name': 'Receiver'},
        });
      }

      final parsed = [
        for (final event in await read())
          (await BinanceApiProfile().tryParseWithDetails(
            event,
            accountId: 'a',
          )).transaction,
      ];
      expect(
        [
          for (final t in parsed)
            t == null ? null : (t.amount, t.type, t.counterpartyName, t.date),
        ],
        [
          (25.0, TransactionType.income, 'Payer', date),
          (10.0, TransactionType.expense, 'Receiver', date),
          null,
        ],
      );
    });
  });

  test('polling now works without a running source and tells errors', () async {
    expect((await p.orchestrator.pollNow()).isActive, isFalse);

    appStateSettings[SettingKey.autoImportEnabled] = '1';
    appStateSettings[SettingKey.binanceApiEnabled] = '1';
    await p.orchestrator.registerSource(await binance.createSource(p.db));
    FakeBinance.addP2p(binance.p2p, 'A', now.subtract(const Duration(days: 1)));

    var result = await p.orchestrator.pollNow();
    expect((result.isActive, result.added, result.error), (true, 1, null));

    result = await p.orchestrator.pollNow();
    expect((result.isActive, result.added, result.error), (true, 0, null));

    // The user has to know about the possible duplicates too
    await p.addAccount('binance', 'Binance', 'USD');
    final date = now.subtract(const Duration(days: 2));
    await p.db
        .into(p.db.transactions)
        .insert(
          TransactionsCompanion.insert(
            id: 'manual',
            date: date,
            accountID: 'binance',
            value: -80,
            type: TransactionType.expense,
            categoryID: const Value('C19'),
          ),
        );
    FakeBinance.addP2p(binance.p2p, 'B', date, amount: '80');
    result = await p.orchestrator.pollNow();
    expect(result.added, 1);
    expect(await p.amounts('duplicate'), [80]);
  });
}
