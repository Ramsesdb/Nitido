import 'package:flutter/foundation.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/raw_capture_event.dart';
import 'package:nitido/core/services/auto_import/allowed_packages.dart';
import 'package:nitido/core/services/auto_import/capture/capture_source.dart';
import 'package:nitido/core/services/auto_import/capture/native_capture.dart';

/// Delivers the notifications of the banks, and their SMS, that Android has
/// left in the queue of [NativeCapture].
///
/// An event only leaves the queue once it is safe, so it can be delivered twice
/// but it is never lost.
class NotificationCaptureSource implements CaptureSource {
  /// Without an answer of the AI, an event is delivered again. After this, it is
  /// given up.
  static const maxRetryAge = Duration(days: 3);

  @override
  Future<bool> Function(RawCaptureEvent event)? onEvent;

  bool _isRunning = false;
  Future<void>? _reading;
  bool _hasMore = false;

  /// The events that could not be saved, and when to try again.
  final Map<int, ({int attempts, DateTime next})> _failed = {};

  @override
  Future<void> start() async {
    _isRunning = true;
    await NativeCapture.instance.configure(
      packages: allowedNotificationPackages(),
      smsSenders: allowedSmsSenders(),
    );
    await readQueue();
  }

  @override
  Future<void> stop() async => _isRunning = false;

  /// Delivers what is waiting. If it is already doing it, it looks again at the
  /// end for what has just arrived.
  Future<void> readQueue() {
    _hasMore = true;
    return _reading ??= _readAll().whenComplete(() => _reading = null);
  }

  Future<void> _readAll() async {
    while (_hasMore && _isRunning) {
      _hasMore = false;
      for (final row in await NativeCapture.instance.pending()) {
        if (!_isRunning) return;
        await _deliver(row);
      }
    }
  }

  Future<void> _deliver(Map<Object?, Object?> row) async {
    final id = row['id'] as int;
    final now = DateTime.now();
    if (_failed[id]?.next.isAfter(now) ?? false) return;

    final postTime = row['postTime'] as int;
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
          ),
        ) ??
        false;

    final createdAt = DateTime.fromMillisecondsSinceEpoch(
      row['createdAt'] as int,
    );
    if (isDone || now.difference(createdAt) > maxRetryAge) {
      await NativeCapture.instance.acknowledge([id]);
      _failed.remove(id);
      return;
    }

    final attempts = (_failed[id]?.attempts ?? 0) + 1;
    _failed[id] = (
      attempts: attempts,
      next: now.add(Duration(minutes: 1 << attempts.clamp(0, 8))),
    );
    debugPrint('NotificationCaptureSource: event $id was not saved');
  }
}
