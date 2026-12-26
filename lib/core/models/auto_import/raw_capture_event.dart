import 'package:flutter/foundation.dart';

import 'capture_channel.dart';

/// Immutable representation of a raw event captured from SMS or a push notification.
///
/// This is the input to the bank profile parsers before any interpretation has been done.
@immutable
class RawCaptureEvent {
  /// The full raw text content of the SMS body or notification body.
  final String rawText;

  /// The sender identifier: SMS short-code/number, or the notification package name.
  final String sender;

  /// Timestamp when the event was received on the device.
  final DateTime receivedAt;

  /// Which channel delivered this event.
  final CaptureChannel channel;

  // -----------------------------------------------------------------
  // Tanda 4 — dedupe-robusto metadata (notification channel only).
  // -----------------------------------------------------------------

  /// Key of the Android notification.
  ///
  /// When Android reposts the SAME logical notification (e.g. BDV updates the
  /// line with a later balance, or the user taps it on some OEMs), the key
  /// usually stays the same. When it differs, we fall back to the content hash.
  final String? nativeNotifId;

  /// Timestamp (epoch ms) when the native OS posted the notification.
  final int? nativeNotifPostTime;

  const RawCaptureEvent({
    required this.rawText,
    required this.sender,
    required this.receivedAt,
    required this.channel,
    this.nativeNotifId,
    this.nativeNotifPostTime,
  });

  /// Without the text, which can have codes: this may end in a log.
  @override
  String toString() {
    return 'RawCaptureEvent('
        'channel: ${channel.dbValue}, '
        'sender: $sender, '
        'receivedAt: $receivedAt, '
        'nativeNotifId: $nativeNotifId'
        ')';
  }
}
