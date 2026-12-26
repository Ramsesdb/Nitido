import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Whether Android lets the app read the notifications, and is doing it.
typedef ListenerStatus = ({
  bool isGranted,
  bool isConnected,
  DateTime? lastEventAt,
});

/// The listener of notifications of `BankNotificationListener.kt` and its queue
/// on disk, which work while the app is closed.
class NativeCapture {
  NativeCapture._();

  static final instance = NativeCapture._();

  @visibleForTesting
  static const channel = MethodChannel('com.nitido.capture/listener');

  static bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Called when there is something new in the queue, or the listener has been
  /// connected or disconnected.
  set onChanged(VoidCallback? callback) => channel.setMethodCallHandler(
    callback == null
        ? null
        : (call) async {
            if (call.method == 'onChanged') callback();
          },
  );

  /// The only things that can be read from now on. If both are empty, nothing
  /// is read and what was in the queue is deleted.
  Future<void> configure({
    required Set<String> packages,
    required Set<String> smsSenders,
  }) async {
    if (!isSupported) return;
    await channel.invokeMethod<void>('configure', {
      'packages': packages.toList(),
      'smsSenders': smsSenders.toList(),
    });
  }

  /// The queue, the oldest first.
  Future<List<Map<Object?, Object?>>> pending() async => isSupported
      ? await channel.invokeListMethod<Map<Object?, Object?>>('pending') ??
            const []
      : const [];

  /// The text of these events is safe in the database, so it can be deleted.
  Future<void> acknowledge(List<int> ids) =>
      channel.invokeMethod<void>('acknowledge', {'ids': ids});

  /// These events could not be saved. They stay in the queue, with the date of the
  /// first time as `failedAt`.
  Future<void> markFailed(List<int> ids) =>
      channel.invokeMethod<void>('failed', {'ids': ids});

  Future<ListenerStatus> status() async {
    final status = isSupported
        ? await channel.invokeMapMethod<String, Object?>('status')
        : null;
    final lastEventAt = status?['lastEventAt'] as int?;

    return (
      isGranted: status?['isGranted'] == true,
      isConnected: status?['isConnected'] == true,
      lastEventAt: lastEventAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(lastEventAt),
    );
  }

  /// Asks Android to connect the listener, if it is not.
  Future<void> reconnect() async {
    if (isSupported) await channel.invokeMethod<void>('reconnect');
  }
}
