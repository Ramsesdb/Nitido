package com.nitido.app

import android.app.Activity
import android.os.Build
import android.view.WindowManager
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Hides the content of the app in the list of recent apps while the user has
 * the lock of the app enabled. See AppLockService in Dart.
 */
object AppLockChannel {
    private const val CHANNEL_NAME = "com.nitido.app/app_lock"

    fun register(activity: Activity, flutterEngine: FlutterEngine) {
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL_NAME,
        ).setMethodCallHandler { call, result ->
            if (call.method == "hideInRecents") {
                hideInRecents(activity, call.arguments as? Boolean ?: false)
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
    }

    private fun hideInRecents(activity: Activity, hide: Boolean) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            activity.setRecentsScreenshotEnabled(!hide)
        } else if (hide) {
            // Before Android 13 this is the only way. It also blocks the
            // screenshots of the user.
            activity.window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        } else {
            activity.window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
    }
}
