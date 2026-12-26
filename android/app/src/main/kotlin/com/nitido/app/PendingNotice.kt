package com.nitido.app

import android.app.Notification
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build

/**
 * Tells that a bank sent something while the app was closed. It does not say
 * the amount, nor the bank.
 */
object PendingNotice {
    fun show(context: Context) {
        val manager = context.getSystemService(NotificationManager::class.java) ?: return

        // It looks like the ones of flutter_local_notifications, so the app opens
        // the pending movements in the same way for both
        val intent = Intent(context, MainActivity::class.java)
            .setAction("SELECT_NOTIFICATION")
            .putExtra("notificationId", NOTIFICATION_ID)
            .putExtra("payload", "pending_imports")
        val pendingIntent = PendingIntent.getActivity(
            context,
            NOTIFICATION_ID,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(context, NitidoApplication.PENDING_CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }
        manager.notify(
            NOTIFICATION_ID,
            builder
                .setSmallIcon(R.drawable.ic_notification)
                .setContentTitle("Nitido")
                .setContentText(context.getString(R.string.pending_notice))
                .setContentIntent(pendingIntent)
                .setAutoCancel(true)
                .setOnlyAlertOnce(true)
                .build(),
        )
    }

    /** The one of LocalNotificationService, that replaces this notice. */
    private const val NOTIFICATION_ID = 8881
}
