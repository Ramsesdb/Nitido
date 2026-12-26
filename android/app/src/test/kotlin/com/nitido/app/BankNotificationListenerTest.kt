package com.nitido.app

import android.app.Application
import android.app.Notification
import android.app.NotificationManager
import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.os.Bundle
import android.os.Parcelable
import android.provider.Settings
import android.service.notification.StatusBarNotification
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.StandardMethodCodec
import org.json.JSONObject
import org.junit.After
import org.junit.Assert.*
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import org.robolectric.shadows.ShadowTelephony
import java.io.File
import java.nio.ByteBuffer

private const val BANK = "com.bancodevenezuela.bdvdigital"
private const val SMS_APP = "com.messages"

/** The side of Dart: it keeps the handler and the calls that it receives. */
private class Dart : BinaryMessenger {
    var handler: BinaryMessenger.BinaryMessageHandler? = null
    val received = mutableListOf<String>()
    private val codec = StandardMethodCodec.INSTANCE

    override fun send(channel: String, message: ByteBuffer?) = send(channel, message, null)
    override fun send(channel: String, message: ByteBuffer?, callback: BinaryMessenger.BinaryReply?) {
        received += codec.decodeMethodCall(message!!.also { it.rewind() }).method
    }
    override fun setMessageHandler(channel: String, handler: BinaryMessenger.BinaryMessageHandler?) {
        this.handler = handler
    }
    fun call(method: String, args: Any? = null): Any? {
        var answer: Any? = null
        val message = codec.encodeMethodCall(MethodCall(method, args)).also { it.rewind() }
        handler!!.onMessage(message) { reply ->
            answer = reply?.let { it.rewind(); codec.decodeEnvelope(it) } ?: "notImplemented"
        }
        return answer
    }
}

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [24, 34], application = Application::class)
class BankNotificationListenerTest {
    private val context: Context get() = RuntimeEnvironment.getApplication()
    private lateinit var listener: BankNotificationListener
    private val queue get() = CaptureQueue.get(context)
    private val dart = Dart()

    @Before fun setUp() {
        ShadowTelephony.ShadowSms.setDefaultSmsPackage(SMS_APP)
        CaptureSettings(context).save(setOf(BANK), setOf("2661", "2662"))
        listener = Robolectric.setupService(BankNotificationListener::class.java)
    }

    @After fun tearDown() {
        CaptureChannel.unregister(dart)
        listener.onDestroy()
        queue.close()
        CaptureQueue::class.java.getDeclaredField("instance").apply { isAccessible = true }.set(null, null)
    }

    private fun notification(pkg: String, title: String?, text: String?, id: Int = 1, time: Long = 1000, extras: (Bundle) -> Unit = {}): StatusBarNotification {
        val n = Notification.Builder(context).setContentTitle(title).setContentText(text).build()
        extras(n.extras)
        return StatusBarNotification(pkg, pkg, id, null, 1, 0, 0, n, android.os.Process.myUserHandle(), time)
    }
    private fun post(pkg: String, title: String?, text: String?, id: Int = 1, time: Long = 1000, extras: (Bundle) -> Unit = {}) =
        listener.onNotificationPosted(notification(pkg, title, text, id, time, extras))
    private fun contents() = queue.pending().map { it["content"] }
    private fun notices() = shadowOf(context.getSystemService(NotificationManager::class.java)).allNotifications

    @Test fun keepsTheNotificationOfABank() {
        post(BANK, "Pago", "Recibiste Bs. 10,00", time = 42)
        val row = queue.pending().single()
        assertEquals(BANK, row["sender"]); assertEquals("Pago", row["title"])
        assertEquals("Recibiste Bs. 10,00", row["content"]); assertEquals(42L, row["postTime"])
        assertEquals(false, row["isSms"])
    }

    @Test fun ignoresOtherAppsAndDoesNotReadTheirText() {
        post("com.chat", "Ana", "Te debo 10,00")
        post(SMS_APP, "Ana", "Te debo 10,00")
        assertTrue(contents().isEmpty())
        assertTrue(notices().isEmpty())
    }

    @Test fun withoutAllowedAppsNothingIsRead() {
        CaptureSettings(context).save(emptySet(), emptySet())
        post(BANK, "Pago", "Bs. 10,00")
        post(SMS_APP, "2661", "Bs. 10,00")
        assertTrue(contents().isEmpty())
    }

    @Test fun readsTheSmsOfABankFromTheAppOfMessages() {
        post(SMS_APP, "2661 (2)", "Recibiste Bs. 10,00")
        val row = queue.pending().single()
        assertEquals("2661", row["sender"]); assertEquals(true, row["isSms"])
    }

    @Test fun readsEveryUnreadSmsOnce() {
        fun message(text: String, time: Long): Parcelable = Bundle().apply { putCharSequence("text", text); putLong("time", time) }
        post(SMS_APP, "2662", "dos") { it.putParcelableArray(Notification.EXTRA_MESSAGES, arrayOf(message("uno", 1), message("dos", 2))) }
        post(SMS_APP, "2662", "tres", time = 2000) { it.putParcelableArray(Notification.EXTRA_MESSAGES, arrayOf(message("uno", 1), message("dos", 2), message("tres", 3))) }
        assertEquals(listOf("uno", "dos", "tres"), contents())
    }

    @Test fun theSameNotificationIsNotAddedAgainAfterItIsSaved() {
        post(BANK, "Pago", "Bs. 10,00")
        post(BANK, "Pago", "Bs. 10,00")
        assertEquals(1, queue.pending().size)
        queue.acknowledge(queue.pending().map { it["id"] as Long })
        post(BANK, "Pago", "Bs. 10,00")
        assertTrue(contents().isEmpty())
        // Another payment of the same amount
        post(BANK, "Pago", "Bs. 10,00", id = 2, time = 5000)
        assertEquals(1, queue.pending().size)
    }

    @Test fun acknowledgeForgetsTheText() {
        post(BANK, "Pago", "Bs. 10,00")
        queue.acknowledge(queue.pending().map { it["id"] as Long })
        queue.readableDatabase.rawQuery("SELECT title || content || notificationKey FROM events", null).use {
            assertTrue(it.moveToFirst()); assertEquals("", it.getString(0))
        }
        assertNotNull(queue.lastEventAt())
    }

    @Test fun whatIsNotSavedNeverExpires() {
        queue.add(CapturedText(BANK, false, "k", "Pago", "Bs. 1,00", 1))
        // The app is closed for months, or the clock of the phone was wrong
        queue.writableDatabase.execSQL("UPDATE events SET createdAt = 1000")
        for (i in 1..CaptureQueue.MAX_DONE + 5) queue.add(CapturedText(BANK, false, "p", "Promo", "promo $i", i + 1L))
        assertEquals(CaptureQueue.MAX_DONE + 6, queue.pending().size)
        assertEquals("Bs. 1,00", contents().first())
        assertFalse(queue.add(CapturedText(BANK, false, "k", "t", "x".repeat(5000), 1)))
    }

    @Test fun whatIsSavedIsForgotten() {
        for (i in 1..CaptureQueue.MAX_DONE + 5) queue.add(CapturedText(BANK, false, "k", "t", "$i", i.toLong()))
        queue.acknowledge(queue.pending().map { it["id"] as Long })
        queue.add(CapturedText(BANK, false, "k", "t", "new", 1))
        assertEquals(CaptureQueue.MAX_DONE + 1, count())

        queue.writableDatabase.execSQL("UPDATE events SET createdAt = createdAt - ${CaptureQueue.MAX_AGE_MS + 1000}")
        queue.add(CapturedText(BANK, false, "k", "t", "newer", 1))
        assertEquals(listOf("new", "newer"), contents())
        assertEquals(2, count())
    }
    private fun count() = queue.readableDatabase.rawQuery("SELECT COUNT(*) FROM events", null).use { it.moveToFirst(); it.getInt(0) }

    @Test fun theFirstFailureIsRemembered() {
        CaptureChannel.register(context, dart)
        post(BANK, "Pago", "Bs. 10,00")
        assertNull(queue.pending().single()["failedAt"])
        val id = queue.pending().single()["id"] as Long
        dart.call("failed", mapOf("ids" to listOf(id)))
        assertNotNull(queue.pending().single()["failedAt"])
        queue.writableDatabase.execSQL("UPDATE events SET failedAt = 5")
        dart.call("failed", mapOf("ids" to listOf(id)))
        assertEquals(5L, queue.pending().single()["failedAt"])
    }

    @Test fun theQueueOfTheFirstVersionIsKept() {
        val file = context.getDatabasePath("nitido_capture.db").also { it.parentFile!!.mkdirs() }
        SQLiteDatabase.openOrCreateDatabase(file, null).use {
            it.execSQL("CREATE TABLE events (id INTEGER PRIMARY KEY AUTOINCREMENT, hash TEXT NOT NULL UNIQUE, sender TEXT NOT NULL, isSms INTEGER NOT NULL, notificationKey TEXT NOT NULL, title TEXT NOT NULL, content TEXT NOT NULL, postTime INTEGER NOT NULL, createdAt INTEGER NOT NULL, isDone INTEGER NOT NULL DEFAULT 0)")
            it.execSQL("INSERT INTO events VALUES (1, 'h', '$BANK', 0, 'k', 'Pago', 'Bs. 1,00', 1, 1, 0)")
            it.version = 1
        }
        post(BANK, "Pago", "Bs. 2,00")
        assertEquals(listOf("Bs. 1,00", "Bs. 2,00"), contents())
    }

    @Test fun codesAreNeverSaved() {
        val texts = JSONObject(File("../../test/auto_import/fixtures/secret_codes.json").readText())
        val dropped = texts.getJSONArray("dropped")
        for (i in 0 until dropped.length()) assertNull(dropped.getString(i), SecretCodes.remove(dropped.getString(i)))
        val kept = texts.getJSONArray("kept")
        for (i in 0 until kept.length()) assertEquals(kept.getString(i), SecretCodes.remove(kept.getString(i)))
        val hidden = texts.getJSONObject("hidden")
        for (text in hidden.keys()) assertEquals(hidden.getString(text), SecretCodes.remove(text))

        // The title is the one that says that it is a code
        post(BANK, "Clave dinamica", "67812345")
        post(BANK, "Clave", "Tu clave es 67812345 para pagar Bs. 500,00", id = 2)
        assertTrue(contents().isEmpty())
        assertTrue(notices().isEmpty())
        post(BANK, "Pago", "Pago realizado por Bs. 500,00 con la clave 67812345", id = 3)
        assertEquals(listOf("Pago realizado por Bs. 500,00 con la clave ****"), contents())
    }

    @Test fun codesInTheListOfSmsAreNotSaved() {
        fun message(text: String, time: Long): Parcelable = Bundle().apply { putCharSequence("text", text); putLong("time", time) }
        post(SMS_APP, "2661", "x") { it.putParcelableArray(Notification.EXTRA_MESSAGES, arrayOf(message("BDV: codigo de verificacion 123456", 1), message("Recibiste Bs. 10,00", 2))) }
        assertEquals(listOf("Recibiste Bs. 10,00"), contents())
    }

    @Test fun theLongTextIsUsedIfTheShortOneIsCut() {
        val long = "Recibiste una transferencia por Bs. 10,00 Ref: 123"
        post(BANK, "Pago", "Recibiste una transferencia...") { it.putCharSequence(Notification.EXTRA_BIG_TEXT, long) }
        post(BANK, "Pago", "$long.", id = 2) { it.putCharSequence(Notification.EXTRA_BIG_TEXT, "Pago") }
        assertEquals(listOf(long, "$long."), contents())
    }

    @Test fun aStrangeNotificationDoesNotStopTheRest() {
        post(BANK, null, null)
        val broken = notification(BANK, "a", "b").also { it.notification.extras = null }
        listener.onNotificationPosted(broken)
        listener.onNotificationPosted(null)
        post(BANK, "Pago", "Bs. 10,00")
        assertEquals(1, queue.pending().size)
    }

    @Test fun readsTheActiveOnesWhenItConnects() {
        shadowOf(listener).addActiveNotification(notification(BANK, "Pago", "Bs. 10,00"))
        shadowOf(listener).addActiveNotification(notification("com.chat", "Ana", "Bs. 10,00"))
        listener.onListenerConnected()
        listener.onListenerConnected()
        assertEquals(1, queue.pending().size)
    }

    @Test fun theNoticeHasNoAmountsAndOpensThePendingOnes() {
        post(BANK, "Promo", "Usa tu tarjeta")
        assertTrue(notices().isEmpty())
        post(BANK, "Pago", "Bs. 10,00")
        val notice = notices().single()
        assertFalse(notice.extras.toString().contains("10,00"))
        assertFalse(notice.extras.toString().contains("Pago"))
        val intent = shadowOf(notice.contentIntent).savedIntent
        assertEquals("SELECT_NOTIFICATION", intent.action)
        assertEquals("pending_imports", intent.getStringExtra("payload"))
        assertEquals(MainActivity::class.java.name, intent.component!!.className)
    }

    @Test fun withTheAppOpenItTellsDartInsteadOfTheUser() {
        CaptureChannel.register(context, dart)
        post(BANK, "Pago", "Bs. 10,00")
        assertEquals(listOf("onChanged"), dart.received)
        assertTrue(notices().isEmpty())
        CaptureChannel.unregister(dart)
        post(BANK, "Pago", "Bs. 20,00", id = 2)
        assertEquals(1, dart.received.size)
        assertEquals(1, notices().size)
    }

    @Test fun dartReadsAcknowledgesAndTurnsOff() {
        CaptureChannel.register(context, dart)
        post(BANK, "Pago", "Bs. 10,00"); post(BANK, "Pago", "Bs. 20,00", id = 2)
        @Suppress("UNCHECKED_CAST")
        val rows = dart.call("pending") as List<Map<String, Any>>
        assertEquals(2, rows.size)
        // Dart sends the small ids as Int
        dart.call("acknowledge", mapOf("ids" to listOf((rows[0]["id"] as Number).toInt())))
        assertEquals(listOf("Bs. 20,00"), contents())
        dart.call("configure", mapOf("packages" to emptyList<String>(), "smsSenders" to emptyList<String>()))
        assertTrue(contents().isEmpty())
        assertTrue(CaptureSettings(context).packages.isEmpty())
        assertEquals("notImplemented", dart.call("other"))
    }

    @Test fun turningItOnReadsWhatIsInTheStatusBar() {
        CaptureSettings(context).save(emptySet(), emptySet())
        CaptureChannel.register(context, dart)
        shadowOf(listener).addActiveNotification(notification(BANK, "Pago", "Bs. 10,00"))
        listener.onListenerConnected()
        assertTrue(contents().isEmpty())
        dart.call("configure", mapOf("packages" to listOf(BANK), "smsSenders" to emptyList<String>()))
        assertEquals(1, queue.pending().size)
    }

    @Test fun whatCouldNotBeSavedIsReadAgainWhenTheAppComesBack() {
        CaptureChannel.register(context, dart)
        queue.writableDatabase.execSQL("CREATE TRIGGER fail BEFORE INSERT ON events BEGIN SELECT RAISE(ABORT, 'disk full'); END")
        shadowOf(listener).addActiveNotification(notification(BANK, "Pago", "Bs. 10,00"))
        listener.onListenerConnected()
        assertTrue(contents().isEmpty())
        queue.writableDatabase.execSQL("DROP TRIGGER fail")
        // The settings are the same ones
        dart.call("configure", mapOf("packages" to listOf(BANK), "smsSenders" to listOf("2661", "2662")))
        assertEquals(1, contents().size)
        queue.acknowledge(queue.pending().map { it["id"] as Long })
        dart.call("configure", mapOf("packages" to listOf(BANK), "smsSenders" to listOf("2661", "2662")))
        assertTrue(contents().isEmpty())
    }

    @Test fun anAmountWithoutDecimalsDeservesANotice() {
        post(BANK, "Pago", "Pago realizado por Bs. 4.500 Ref: 123")
        assertEquals(1, notices().size)
    }

    @Test fun theStatusIsTheOneOfThisListener() {
        CaptureChannel.register(context, dart)
        fun status() = dart.call("status") as Map<*, *>
        val old = "com.nitido.app/notification.listener.service.NotificationListener"
        Settings.Secure.putString(context.contentResolver, "enabled_notification_listeners", old)
        assertEquals(false, status()["isGranted"])
        Settings.Secure.putString(context.contentResolver, "enabled_notification_listeners",
            "$old:" + BankNotificationListener.component(context).flattenToString())
        assertEquals(true, status()["isGranted"])
        assertEquals(false, status()["isConnected"])
        listener.onListenerConnected()
        assertEquals(true, status()["isConnected"])
        listener.onListenerDisconnected()
        assertEquals(false, status()["isConnected"])
    }
}
