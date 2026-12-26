import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/raw_capture_event.dart';
import 'package:nitido/core/services/auto_import/capture/capture_source.dart';
import 'package:nitido/core/services/auto_import/capture/native_capture.dart';

/// Delivers the notifications of the banks, and their SMS, that Android has
/// left in the queue of [NativeCapture].
///
/// An event only leaves the queue once it is safe, so it can be delivered twice
/// but it is never lost.
class NotificationCaptureSource implements CaptureSource {
  /// How long an event waits for the AI, since the first time that it did not
  /// answer. The time with the app closed does not count.
  static const maxRetryTime = Duration(days: 3);

  @override
  Future<bool> Function(RawCaptureEvent event)? onEvent;

  @override
  Future<void> Function(bool isAllDone)? onIdle;

  bool _isRunning = false;
  Future<void>? _reading;
  bool _hasMore = false;
  Timer? _retryTimer;

  /// The events that could not be saved, and when to try again.
  final Map<int, ({int attempts, DateTime next})> _failed = {};

  @override
  Future<void> start() {
    _isRunning = true;
    return readQueue();
  }

  @override
  Future<void> stop() async {
    _isRunning = false;
    _retryTimer?.cancel();
  }

  /// Delivers what is waiting. If it is already doing it, it looks again at the
  /// end for what has just arrived.
  Future<void> readQueue() {
    if (!_isRunning) return Future.value();
    _hasMore = true;
    return _reading ??= _readAll();
  }

  Future<void> _readAll() async {
    var isAllDone = false;
    try {
      while (_hasMore && _isRunning) {
        _hasMore = false;
        final rows = await NativeCapture.instance.pending();
        _failed.removeWhere((id, _) => rows.every((row) => row['id'] != id));

        for (final row in rows) {
          if (!_isRunning) break;
          await _deliver(row);
        }
      }
      isAllDone = _failed.isEmpty;
    } finally {
      _reading = null;
      if (!isAllDone) _scheduleRetry();
      await onIdle?.call(isAllDone);
    }
  }

  void _scheduleRetry() {
    _retryTimer?.cancel();
    if (!_isRunning) return;

    final now = DateTime.now();
    var next = now.add(const Duration(hours: 1));
    // Without any, it is the queue that could not be read
    if (_failed.isEmpty) next = now.add(const Duration(minutes: 1));
    for (final event in _failed.values) {
      if (event.next.isBefore(next)) next = event.next;
    }
    _retryTimer = Timer(next.difference(now), () {
      // Even if the clock of the phone has changed
      _failed.updateAll(
        (_, event) => event.next.isAfter(next)
            ? event
            : (attempts: event.attempts, next: DateTime(0)),
      );
      readQueue().catchError(
        (Object e) => debugPrint('NotificationCaptureSource: ${e.runtimeType}'),
      );
    });
  }

  Future<void> _deliver(Map<Object?, Object?> row) async {
    final id = row['id'] as int;
    final now = DateTime.now();
    if (_failed[id]?.next.isAfter(now) ?? false) return;

    final postTime = row['postTime'] as int;
    final failedAt = row['failedAt'] as int?;
    final isSms = row['isSms'] == true;
    final content = '${row['content'] ?? ''}';

    final isDone =
        await onEvent?.call(
          RawCaptureEvent(
            rawText: isSms ? content : '${row['title'] ?? ''}\n$content',
            sender: '${row['sender']}',
            receivedAt: DateTime.fromMillisecondsSinceEpoch(postTime),
            channel: isSms ? CaptureChannel.sms : CaptureChannel.notification,
            nativeNotifId: '${row['key']}',
            nativeNotifPostTime: postTime,
            isLastAttempt:
                failedAt != null &&
                now.difference(DateTime.fromMillisecondsSinceEpoch(failedAt)) >
                    maxRetryTime,
          ),
        ) ??
        false;

    if (isDone) {
      await NativeCapture.instance.acknowledge([id]);
      _failed.remove(id);
      return;
    }

    // It was turned off in the meantime
    if (!_isRunning) return;

    final attempts = (_failed[id]?.attempts ?? 0) + 1;
    _failed[id] = (
      attempts: attempts,
      next: now.add(Duration(minutes: 1 << attempts.clamp(0, 5))),
    );
    debugPrint('NotificationCaptureSource: event $id was not saved');
    if (failedAt == null) await NativeCapture.instance.markFailed([id]);
  }
}
