import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/raw_capture_event.dart';
import 'package:nitido/core/services/auto_import/binance/binance_api_client.dart';
import 'package:nitido/core/services/auto_import/binance/binance_api_exception.dart';
import 'package:nitido/core/services/auto_import/binance/binance_balance.dart';
import 'package:nitido/core/services/auto_import/binance/binance_dates.dart';
import 'package:nitido/core/services/auto_import/binance/binance_sync_state.dart';
import 'package:nitido/core/services/auto_import/capture/capture_source.dart';
import 'package:nitido/core/services/firebase_sync_service.dart';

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
/// It does not go past a movement until [onEvent] says that it is safe.
///
/// While it is running it reads Binance every [pollInterval]. After an error it
/// tries again sooner, and waits more and more if it goes on.
class BinanceApiCaptureSource implements CaptureSource {
  final BinanceApiClient _client;
  final BinanceSyncState _state;
  final BinanceBalance _balance;

  bool _isRunning = false;
  bool _isStopped = false;
  Timer? _timer;
  Future<Object?>? _currentPoll;

  /// In a row.
  int _failures = 0;

  /// The user can come back to the app many times in a minute.
  DateTime? _notBefore;

  DateTime _deadline = DateTime.now();

  /// More than enough for the longest history, but a poll cannot last forever.
  static const _maxDuration = Duration(minutes: 3);

  final Duration pollInterval;

  /// Receives each finished movement.
  @override
  Future<bool> Function(RawCaptureEvent event)? onEvent;

  @override
  Future<void> Function(bool isAllDone)? onIdle;

  BinanceApiCaptureSource({
    AppDB? db,
    BinanceApiClient? client,
    Duration pollInterval = const Duration(minutes: 15),
    FirebaseSyncService? sync,
  }) : this._(
         db ?? AppDB.instance,
         client ?? BinanceApiClient(),
         pollInterval,
         sync,
       );

  BinanceApiCaptureSource._(
    AppDB db,
    this._client,
    this.pollInterval,
    FirebaseSyncService? sync,
  ) : _state = BinanceSyncState(db),
      _balance = BinanceBalance(db, sync: sync);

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
  Future<void> start() async {
    if (_isRunning) return;
    _isRunning = true;

    // Deferred so the first screen can render before: it also uses the database.
    final delay = _notBefore?.difference(DateTime.now()) ?? Duration.zero;
    _schedule(delay > _firstDelay ? delay : _firstDelay);
  }

  static const _firstDelay = Duration(seconds: 5);

  /// The app is not visible: it finishes what it is reading, and nothing else.
  void pause() {
    _isRunning = false;
    _timer?.cancel();
  }

  @override
  Future<void> stop() async {
    pause();
    _isStopped = true;
  }

  void _schedule(Duration delay) {
    _timer?.cancel();
    if (_isRunning) _timer = Timer(delay, poll);
  }

  /// Reads the new movements and the balance.
  ///
  /// Returns the first error, or null if everything could be read and saved. If
  /// there is another poll running, it waits for that one.
  Future<Object?> poll() => _currentPoll ??= _poll()
      .then((error) async {
        _failures = error == null ? 0 : _failures + 1;
        final wait = Duration(minutes: 1 << (_failures - 1).clamp(0, 6));
        _notBefore = DateTime.now().add(wait);
        _schedule(error == null ? pollInterval : wait);
        await onIdle?.call(error == null);
        return error;
      })
      .whenComplete(() => _currentPoll = null);

  Future<Object?> _poll() async {
    Object? firstError;
    _deadline = DateTime.now().add(_maxDuration);

    Future<void> run(String step, Future<void> Function() action) async {
      if (_isStopped) return;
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
    final generation = _state.db.dataGeneration;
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
          await _state.setCursor(endpoint.sender, next, generation: generation);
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
      if (_isStopped || DateTime.now().isAfter(_deadline)) {
        throw TimeoutException('Reading ${endpoint.sender}');
      }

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
