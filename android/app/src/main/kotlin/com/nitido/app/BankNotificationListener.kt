package com.nitido.app

import android.app.Notification
import android.content.ComponentName
import android.content.Context
import android.os.Bundle
import android.provider.Settings
import android.provider.Telephony
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import android.util.Log

/**
 * Reads the notifications of the banks that the user has chosen, and nothing
 * else.
 *
 * Android gives it the ones of every app, so the package is checked before
 * looking at the text. What it reads only goes to [CaptureQueue].
 */
class BankNotificationListener : NotificationListenerService() {

    override fun onListenerConnected() {
        current = this
        readActiveNotifications()
        CaptureChannel.notifyDart()
    }

    override fun onListenerDisconnected() {
        if (current === this) current = null
        CaptureChannel.notifyDart()
    }

    override fun onDestroy() {
        if (current === this) current = null
        super.onDestroy()
    }

    override fun onNotificationPosted(sbn: StatusBarNotification?) = read(listOfNotNull(sbn))

    /** The ones that arrived while the listener was not running. */
    fun readActiveNotifications() {
        val active = try {
            activeNotifications.orEmpty().toList()
        } catch (e: Exception) {
            logError(e)
            return
        }
        read(active)
    }

    private fun read(notifications: List<StatusBarNotification>) {
        val added = mutableListOf<CapturedText>()
        for (sbn in notifications) {
            // A strange notification of any app cannot stop the rest
            try {
                for (text in textsOf(sbn).mapNotNull(::withoutCodes)) {
                    if (CaptureQueue.get(this).add(text)) added += text
                }
            } catch (e: Exception) {
                logError(e)
            }
        }
        if (added.isEmpty()) return

        try {
            // Without the app there is nobody to tell the user about it
            if (!CaptureChannel.notifyDart() && added.any { AMOUNT.containsMatchIn(it.content) }) {
                PendingNotice.show(this)
            }
        } catch (e: Exception) {
            logError(e)
        }
    }

    private fun textsOf(sbn: StatusBarNotification): List<CapturedText> {
        val settings = CaptureSettings(this)
        if (sbn.packageName in settings.packages) {
            val extras = sbn.notification.extras
            val title = extras.text(Notification.EXTRA_TITLE)
            val content = extras.content()
            if (content.isEmpty()) return emptyList()

            return listOf(
                CapturedText(sbn.packageName, false, sbn.key, title, content, sbn.postTime),
            )
        }

        val smsSenders = settings.smsSenders
        if (smsSenders.isEmpty() ||
            sbn.packageName != Telephony.Sms.getDefaultSmsPackage(this)
        ) {
            return emptyList()
        }
        val extras = sbn.notification.extras
        val sender = phoneOf(extras.text(Notification.EXTRA_TITLE))
        if (sender !in smsSenders) return emptyList()

        fun sms(text: String, time: Long) =
            CapturedText(sender, true, sbn.key, "", text, time)

        // The apps of messages put all the unread ones in the same notification
        @Suppress("DEPRECATION")
        val messages = extras.getParcelableArray(Notification.EXTRA_MESSAGES)
            ?.filterIsInstance<Bundle>()
            ?.filter { it.text("text").isNotEmpty() && it.getLong("time") > 0 }
            .orEmpty()
        if (messages.isNotEmpty()) return messages.map { sms(it.text("text"), it.getLong("time")) }

        val content = extras.content()
        return if (content.isEmpty()) emptyList() else listOf(sms(content, sbn.postTime))
    }

    /** The title can say that the text is a code. */
    private fun withoutCodes(text: CapturedText): CapturedText? {
        val title = text.title.replace('\n', ' ')
        val clean = SecretCodes.remove("$title\n${text.content}") ?: return null
        return text.copy(title = clean.substringBefore('\n'), content = clean.substringAfter('\n'))
    }

    companion object {
        private const val TAG = "NitidoCapture"

        /** Without an amount, it does not deserve a notice. */
        private val AMOUNT = Regex(
            """(?:\bbs\.?s?|\$|\busd)\.?\s*\d|\d[.,]\d{2}(?!\d)""",
            RegexOption.IGNORE_CASE,
        )

        /** The running listener, or null if Android is not using it. */
        @Volatile
        var current: BankNotificationListener? = null
            private set

        fun component(context: Context) =
            ComponentName(context, BankNotificationListener::class.java)

        /** Whether the user gave the access to notifications to this class. */
        fun isGranted(context: Context): Boolean =
            Settings.Secure
                .getString(context.contentResolver, "enabled_notification_listeners")
                .orEmpty()
                .split(":")
                .any { ComponentName.unflattenFromString(it) == component(context) }

        /** Asks Android to connect the listener again. It does nothing if it is running. */
        fun reconnect(context: Context) {
            if (current == null && isGranted(context)) requestRebind(component(context))
        }

        /** "2661", also when the app writes "2 661" or "2661 (3)". */
        private fun phoneOf(title: String) =
            title.replace(Regex("""\s*\(\d+\)\s*$"""), "").filterNot { it in " -+\u200e\u202a\u202c" }

        private fun Bundle.text(key: String) = getCharSequence(key)?.toString()?.trim().orEmpty()

        /** The short text can be the start of the long one, or a summary of it. */
        private fun Bundle.content() =
            listOf(text(Notification.EXTRA_TEXT), text(Notification.EXTRA_BIG_TEXT))
                .maxBy { it.length }

        /** Only the class: the message could have the text of the notification. */
        private fun logError(e: Exception) = Log.w(TAG, e.javaClass.simpleName)
    }
}
