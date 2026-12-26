package com.nitido.app

import android.content.ContentValues
import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper
import java.security.MessageDigest

/** The text of a bank, waiting until Dart has saved it. */
data class CapturedText(
    /** The package of the app, or the number of the bank if it is an SMS. */
    val sender: String,
    val isSms: Boolean,
    val notificationKey: String,
    val title: String,
    val content: String,
    val postTime: Long,
)

/**
 * Private queue on disk with the notifications of the banks, so nothing is lost
 * while the app is closed.
 *
 * Once Dart has saved one, only its hash stays, to recognize the notifications
 * that are still in the status bar the next time that they are read. Until then
 * the text does not expire, however long the app is closed.
 */
class CaptureQueue(context: Context) :
    SQLiteOpenHelper(context.applicationContext, "nitido_capture.db", null, 2) {

    override fun onCreate(db: SQLiteDatabase) {
        db.execSQL(
            """
            CREATE TABLE events (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                hash TEXT NOT NULL UNIQUE,
                sender TEXT NOT NULL,
                isSms INTEGER NOT NULL,
                notificationKey TEXT NOT NULL,
                title TEXT NOT NULL,
                content TEXT NOT NULL,
                postTime INTEGER NOT NULL,
                createdAt INTEGER NOT NULL,
                isDone INTEGER NOT NULL DEFAULT 0,
                failedAt INTEGER
            )
            """,
        )
    }

    override fun onUpgrade(db: SQLiteDatabase, oldVersion: Int, newVersion: Int) {
        if (oldVersion < 2) db.execSQL("ALTER TABLE events ADD COLUMN failedAt INTEGER")
    }

    /** Returns false if it was already here, or if it is too long to be a payment. */
    fun add(event: CapturedText): Boolean {
        if (event.title.length + event.content.length > MAX_LENGTH) return false

        val db = writableDatabase
        val now = System.currentTimeMillis()
        val id = db.insertWithOnConflict(
            "events",
            null,
            ContentValues().apply {
                put("hash", hash(event))
                put("sender", event.sender)
                put("isSms", if (event.isSms) 1 else 0)
                put("notificationKey", event.notificationKey)
                put("title", event.title)
                put("content", event.content)
                put("postTime", event.postTime)
                put("createdAt", now)
            },
            SQLiteDatabase.CONFLICT_IGNORE,
        )
        if (id == -1L) return false

        db.delete("events", "isDone = 1 AND createdAt < ?", arrayOf("${now - MAX_AGE_MS}"))
        keepNewest(db, isDone = 1, limit = MAX_DONE)
        keepNewest(db, isDone = 0, limit = MAX_PENDING)
        return true
    }

    private fun keepNewest(db: SQLiteDatabase, isDone: Int, limit: Int) = db.execSQL(
        "DELETE FROM events WHERE isDone = $isDone AND id NOT IN " +
            "(SELECT id FROM events WHERE isDone = $isDone ORDER BY id DESC LIMIT $limit)",
    )

    /** What Dart has not saved yet, the oldest first, as the channel sends it. */
    fun pending(): List<Map<String, Any?>> {
        val events = mutableListOf<Map<String, Any?>>()

        readableDatabase.rawQuery(
            "SELECT id, sender, isSms, notificationKey, title, content, postTime, failedAt " +
                "FROM events WHERE isDone = 0 ORDER BY postTime, id",
            null,
        ).use {
            while (it.moveToNext()) {
                events += mapOf(
                    "id" to it.getLong(0),
                    "sender" to it.getString(1),
                    "isSms" to (it.getInt(2) == 1),
                    "key" to it.getString(3),
                    "title" to it.getString(4),
                    "content" to it.getString(5),
                    "postTime" to it.getLong(6),
                    "failedAt" to if (it.isNull(7)) null else it.getLong(7),
                )
            }
        }
        return events
    }

    /** Forgets the texts that are already safe in the database of the app. */
    fun acknowledge(ids: List<Long>) {
        val db = writableDatabase
        for (id in ids) {
            db.execSQL(
                "UPDATE events SET isDone = 1, notificationKey = '', title = '', content = '' " +
                    "WHERE id = ?",
                arrayOf<Any>(id),
            )
        }
    }

    /** Dart could not save them: it needs to know since when it has been trying. */
    fun markFailed(ids: List<Long>) {
        val now = System.currentTimeMillis()
        for (id in ids) {
            writableDatabase.execSQL(
                "UPDATE events SET failedAt = ? WHERE id = ? AND failedAt IS NULL",
                arrayOf<Any>(now, id),
            )
        }
    }

    /** Deletes the texts that nobody is going to read. */
    fun clearPending() {
        writableDatabase.delete("events", "isDone = 0", null)
    }

    /** When something of a bank was read for the last time. */
    fun lastEventAt(): Long? =
        readableDatabase.rawQuery("SELECT MAX(createdAt) FROM events", null).use {
            if (it.moveToFirst() && !it.isNull(0)) it.getLong(0) else null
        }

    private fun hash(event: CapturedText): String =
        MessageDigest.getInstance("SHA-256")
            .digest(
                listOf(
                    event.sender,
                    event.notificationKey,
                    event.postTime,
                    event.title,
                    event.content,
                ).joinToString("\u0000").toByteArray(),
            )
            .joinToString("") { "%02x".format(it) }

    companion object {
        const val MAX_DONE = 500

        /** Years of payments: only to not fill the phone if something goes wrong. */
        const val MAX_PENDING = 5000
        const val MAX_LENGTH = 4096
        const val MAX_AGE_MS = 30L * 24 * 60 * 60 * 1000

        @Volatile
        private var instance: CaptureQueue? = null

        fun get(context: Context): CaptureQueue =
            instance ?: synchronized(this) {
                instance ?: CaptureQueue(context).also { instance = it }
            }
    }
}
