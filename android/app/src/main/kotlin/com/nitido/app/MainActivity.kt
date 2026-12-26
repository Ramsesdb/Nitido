package com.nitido.app

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity: FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Tanda 3: OEM-specific deep-links for autostart settings.
        DeviceQuirksChannel.register(applicationContext, flutterEngine)
        AppLockChannel.register(this, flutterEngine)
        ClipboardChannel.register(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        CaptureChannel.register(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        CaptureChannel.unregister(flutterEngine.dartExecutor.binaryMessenger)
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
