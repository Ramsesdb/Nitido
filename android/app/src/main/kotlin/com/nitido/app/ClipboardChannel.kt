package com.nitido.app

import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.os.Build
import android.os.PersistableBundle
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * Copies text that names the accounts or the money of the user. Android 13 and
 * later hide it in the preview of the clipboard. See sensitive_clipboard.dart.
 */
object ClipboardChannel {
    private const val CHANNEL_NAME = "com.nitido.app/clipboard"

    fun register(context: Context, messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL_NAME).setMethodCallHandler { call, result ->
            val text = call.arguments as? String
            if (call.method == "copySensitive" && text != null) {
                copySensitive(context, text)
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
    }

    private fun copySensitive(context: Context, text: String) {
        val clip = ClipData.newPlainText("Nitido", text)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            clip.description.extras = PersistableBundle().apply {
                // ClipDescription.EXTRA_IS_SENSITIVE, a constant of Android 13
                putBoolean("android.content.extra.IS_SENSITIVE", true)
            }
        }
        val clipboard = context.getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
        clipboard.setPrimaryClip(clip)
    }
}
