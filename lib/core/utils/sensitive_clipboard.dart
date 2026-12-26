import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Copies a [text] with names of accounts or money. Android 13 and later do not
/// show it in the preview of the clipboard. See `ClipboardChannel.kt`.
Future<void> copySensitive(String text) async {
  if (defaultTargetPlatform == TargetPlatform.android) {
    const channel = MethodChannel('com.nitido.app/clipboard');
    try {
      return await channel.invokeMethod('copySensitive', text);
    } on MissingPluginException {
      // Without the native side
    }
  }
  await Clipboard.setData(ClipboardData(text: text));
}
