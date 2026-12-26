import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/raw_capture_event.dart';
import 'package:nitido/core/services/auto_import/binance/binance_api_client.dart';
import 'package:nitido/core/services/auto_import/binance/binance_api_exception.dart';
import 'package:nitido/core/services/auto_import/binance/binance_balance.dart';
import 'package:nitido/core/services/auto_import/binance/binance_credentials_store.dart';
import 'package:nitido/core/services/auto_import/binance/binance_dates.dart';
import 'package:nitido/core/services/auto_import/binance/binance_sync_state.dart';
import 'package:nitido/core/services/auto_import/capture/capture_source.dart';

typedef _Item = Map<String, dynamic>;

/// One of the lists of movements of Binance.
class _Endpoint {
  const _Endpoint(
    this.sender,
    this.fetch, {
    this.pageSize = BinanceApiClient.pageSize,
    this.hasPages = true,
    required this.unfinishedStatuses,
  });

  /// Also the name of its cursor.
  final String sender;

  final Future<List<_Item>> Function(DateTime since, DateTime until, int page)
  fetch;

  final int pageSize;
  final bool hasPages;

  /// The movements with one of these can still be completed.
  final Set<Object> unfinishedStatuses;

  bool isUnfinished(_Item item) {
    final status = item['orderStatus'] ?? item['status'];
    return unfinishedStatuses.contains(
      status is String ? status.toUpperCase() : status,
    );
  }
}

/// Capture source that polls the Binance REST API for the history of
/// transactions (C2C, fiat, Pay, deposits and withdrawals).
///
/// Unlike the other sources, it does not use [events]: it needs to know that
/// each movement is safe before going past it, so it gives them to [onEvent].
class BinanceApiCaptureSource implements CaptureSource {
  final BinanceApiClient _client;
  final BinanceCredentialsStore _credentialsStore;
  final BinanceSyncState _state;
  final BinanceBalance _balance;

  Timer? _timer;
  Future<Object?>? _currentPoll;

  final Duration pollInterval;

  /// Receives each finished movement. It returns whether the movement does not
  /// have to be read again.
  Future<bool> Function(RawCaptureEvent event)? onEvent;

  BinanceApiCaptureSource({
    AppDB? db,
    BinanceApiClient? client,
    BinanceCredentialsStore? credentialsStore,
    Duration pollInterval = const Duration(minutes: 15),
  }) : this._(
         db ?? AppDB.instance,
         client ?? BinanceApiClient(),
         credentialsStore ?? BinanceCredentialsStore.instance,
         pollInterval,
       );

  BinanceApiCaptureSource._(
    AppDB db,
    this._client,
    this._credentialsStore,
    this.pollInterval,
  ) : _state = BinanceSyncState(db),
      _balance = BinanceBalance(db);

  late final List<_Endpoint> _endpoints = [
    _Endpoint(
      'binance:c2c_p2p',
      (since, until, page) =>
          _client.getC2cOrderHistory(since: since, until: until, page: page),
      unfinishedStatuses: const {
        'PENDING',
        'TRADING',
        'BUYER_PAYED',
        'DISTRIBUTING',
        'IN_APPEAL',
      },
    ),
    for (final (sender, type) in [
      ('binance:fiat_order_deposit', '0'),
      ('binance:fiat_order_withdraw', '1'),
    ])
      _Endpoint(
        sender,
        (since, until, page) => _client.getFiatOrders(
          since: since,
          until: until,
          page: page,
          transactionType: type,
        ),
        unfinishedStatuses: const {'PROCESSING', 'PENDING'},
      ),
    _Endpoint(
      'binance:fiat_payment',
      (since, until, page) =>
          _client.getFiatPayments(since: since, until: until, page: page),
      unfinishedStatuses: const {'PROCESSING', 'PENDING'},
    ),
    _Endpoint(
      'binance:pay',
      (since, until, _) =>
          _client.getPayTransactions(since: since, until: until),
      hasPages: false,
      unfinishedStatuses: const {'PROCESSING', 'PENDING', 'INITIAL'},
    ),
    _Endpoint(
      'binance:deposit',
      (since, until, page) =>
          _client.getCapitalDeposits(since: since, until: until, page: page),
      pageSize: BinanceApiClient.capitalPageSize,
      // Pending, credited but locked, waiting for the user
      unfinishedStatuses: const {0, 6, 8},
    ),
    _Endpoint(
      'binance:withdraw',
      (since, until, page) =>
          _client.getCapitalWithdrawals(since: since, until: until, page: page),
      pageSize: BinanceApiClient.capitalPageSize,
      // Email sent, awaiting approval, processing
      unfinishedStatuses: const {0, 2, 4},
    ),
  ];

  @override
  CaptureChannel get channel => CaptureChannel.api;

  @override
  Stream<RawCaptureEvent> get events => const Stream.empty();

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<bool> hasPermission() => _credentialsStore.hasCredentials();

  @override
  Future<bool> requestPermission() => hasPermission();

  @override
  Future<void> start() async {
    if (!await _credentialsStore.hasCredentials()) {
      debugPrint(
        'BinanceApiCaptureSource: No Binance credentials — skipping API polling',
      );
      return;
    }

    _timer?.cancel();
    _timer = Timer.periodic(pollInterval, (_) => poll());

    // Defer the initial poll so the home dashboard can render first.
    // The sequential Binance HTTP calls would otherwise contend with
    // main-isolate DB access during startup, causing ~2s of jank.
    // If [stop] is called within this 5s window, _timer is nulled and
    // the deferred poll becomes a no-op.
    Future.delayed(const Duration(seconds: 5), () {
      if (_timer == null) return; // stopped before first poll
      poll();
    });
  }

  @override
  Future<void> stop() async {
    _timer?.cancel();
    _timer = null;
  }

  /// Reads the new movements and the balance.
  ///
  /// Returns the first error, or null if everything could be read and saved. If
  /// there is another poll running, it waits for that one.
  Future<Object?> poll() =>
      _currentPoll ??= _poll().whenComplete(() => _currentPoll = null);

  Future<Object?> _poll() async {
    Object? firstError;

    Future<void> run(String step, Future<void> Function() action) async {
      try {
        await action();
      } catch (e) {
        firstError ??= e;
        debugPrint('BinanceApiCaptureSource: error in $step: $e');
      }
    }

    // Without the old cursors, what they did not reach would be skipped
    try {
      await _state.migrateOldCursors();
    } catch (e) {
      debugPrint('BinanceApiCaptureSource: error reading the old cursors: $e');
      return e;
    }

    // Every request is rejected if the clock of the phone is wrong
    await run('server time', _client.syncServerTime);

    for (final endpoint in _endpoints) {
      await run(endpoint.sender, () => _readEndpoint(endpoint));
    }
    await run('balance', () => _balance.sync(_client));

    return firstError;
  }

  /// See [BinanceBalance.sync]. Returns false if it could not be read.
  Future<bool> syncBalance({bool force = false}) async {
    try {
      // It forgets the old cursors
      await _state.migrateOldCursors();
      await _client.syncServerTime();
      return await _balance.sync(_client, force: force);
    } catch (e) {
      debugPrint('BinanceApiCaptureSource: error reading the balance: $e');
      return false;
    }
  }

  /// The first time, only the last month.
  static const _firstPeriod = Duration(days: 30);

  /// Read again in every poll, in case something appears or changes later. The
  /// movements that are already saved are skipped by their reference.
  static const _overlap = Duration(days: 7);

  /// Binance does not accept longer periods in all the lists.
  static const _longestPeriod = Duration(days: 30);

  Future<void> _readEndpoint(_Endpoint endpoint) async {
    final now = DateTime.now();
    var cursor = await _state.getCursor(endpoint.sender);

    // The clock of the phone was ahead
    if (cursor != null && cursor.isAfter(now)) cursor = null;

    var since = cursor?.subtract(_overlap) ?? now.subtract(_firstPeriod);
    var isComplete = true;
    BinanceApiException? refused;

    while (since.isBefore(now)) {
      final end = since.add(_longestPeriod);
      final until = end.isAfter(now) ? now : end;
      final DateTime? missingSince;

      try {
        missingSince = await _readPeriod(endpoint, since, until);
      } on BinanceApiException catch (e) {
        // Binance does not tell movements that are too old. The cursor only goes
        // past them once a later period could be read.
        final isOld = until.isBefore(now.subtract(_firstPeriod));
        if (!e.isRefused || !isOld) rethrow;
        refused = e;
        since = until;
        continue;
      }

      // It cannot go past something that is missing
      if (isComplete) {
        final next = missingSince ?? until;
        if (cursor == null || next.isAfter(cursor)) {
          await _state.setCursor(endpoint.sender, next);
        }
      }
      isComplete = isComplete && missingSince == null;
      since = until;
    }

    if (refused != null) throw refused;
  }

  /// Reads one period. Returns the date of the oldest movement that has to be
  /// read again: because it is not finished, or because it was not saved.
  Future<DateTime?> _readPeriod(
    _Endpoint endpoint,
    DateTime since,
    DateTime until,
  ) async {
    // An order that never ends cannot hold the cursor forever
    final oldestUnfinished = DateTime.now().subtract(_firstPeriod);
    DateTime? missingSince;

    for (final item in await _fetchAll(endpoint, since, until)) {
      final date = binanceItemDate(item);
      final bool isDone;

      if (endpoint.isUnfinished(item)) {
        isDone = date != null && date.isBefore(oldestUnfinished);
      } else {
        isDone =
            await onEvent?.call(
              RawCaptureEvent(
                rawText: jsonEncode(item),
                sender: endpoint.sender,
                receivedAt: date ?? DateTime.now(),
                channel: CaptureChannel.api,
              ),
            ) ??
            false;
      }

      final missing = date ?? since;
      if (!isDone && (missingSince == null || missing.isBefore(missingSince))) {
        missingSince = missing;
      }
    }

    return missingSince;
  }

  Future<List<_Item>> _fetchAll(
    _Endpoint endpoint,
    DateTime since,
    DateTime until,
  ) async {
    final items = <_Item>[];

    for (var page = 1; ; page++) {
      final rows = await endpoint.fetch(since, until, page);
      final isFull = rows.length >= endpoint.pageSize;

      if (isFull && !endpoint.hasPages) {
        final half = until.difference(since) ~/ 2;
        if (half < const Duration(seconds: 1)) return rows;

        return [
          ...await _fetchAll(endpoint, since, since.add(half)),
          ...await _fetchAll(endpoint, since.add(half), until),
        ];
      }

      items.addAll(rows);
      if (!isFull) return items;
    }
  }
}
