package com.nitido.app

import android.content.Context

/**
 * What the user allows to read. Dart writes it, and the listener reads it even
 * when the app is closed. When it is empty, nothing is read.
 */
class CaptureSettings(context: Context) {
    private val prefs = context.applicationContext
        .getSharedPreferences("nitido_capture", Context.MODE_PRIVATE)

    val packages: Set<String>
        get() = prefs.getStringSet(PACKAGES, null).orEmpty()

    /** The numbers of the banks whose SMS can be read. */
    val smsSenders: Set<String>
        get() = prefs.getStringSet(SMS_SENDERS, null).orEmpty()

    fun save(packages: Set<String>, smsSenders: Set<String>) {
        prefs.edit()
            .putStringSet(PACKAGES, packages)
            .putStringSet(SMS_SENDERS, smsSenders)
            .apply()
    }

    private companion object {
        const val PACKAGES = "packages"
        const val SMS_SENDERS = "smsSenders"
    }
}
