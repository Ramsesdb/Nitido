package com.nitido.app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.media.AudioAttributes
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.app.FlutterApplication

/**
 * Creates the notification channel before anything can use it: the listener of
 * the banks can run while the app is closed.
 *
 * The ID, name, description, and importance MUST stay in sync with
 * `LocalNotificationService` in lib/core/services/auto_import/background/.
 */
class NitidoApplication : FlutterApplication() {

    override fun onCreate() {
        ensureNotificationChannels()
        super.onCreate()
    }

    private fun ensureNotificationChannels() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return

        val nm = getSystemService(NotificationManager::class.java) ?: return

        // createNotificationChannel is idempotent: if a channel with the same
        // ID already exists, the system keeps user-facing settings (sound,
        // vibration, importance overrides) which is what we want.

        // The one of the old permanent service
        nm.deleteNotificationChannel("nitido_capture")

        // Pending-imports channel — default importance, sound + vibration,
        // shows badge. Mirrors LocalNotificationService.pendingChannelId
        // in Dart (importance: Importance.defaultImportance, playSound: true,
        // enableVibration: true, showBadge: true).
        val pending = NotificationChannel(
            PENDING_CHANNEL_ID,
            PENDING_CHANNEL_NAME,
            NotificationManager.IMPORTANCE_DEFAULT,
        ).apply {
            description = PENDING_CHANNEL_DESC
            setShowBadge(true)
            enableVibration(true)
            val defaultSound: Uri = Settings.System.DEFAULT_NOTIFICATION_URI
            val audioAttrs = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()
            setSound(defaultSound, audioAttrs)
        }
        nm.createNotificationChannel(pending)
    }

    companion object {
        // MUST match LocalNotificationService.pendingChannelId (Dart).
        const val PENDING_CHANNEL_ID = "nitido_pending"
        private const val PENDING_CHANNEL_NAME = "Movimientos por revisar"
        private const val PENDING_CHANNEL_DESC =
            "Notificaciones cuando se capturan nuevos movimientos"
    }
}
