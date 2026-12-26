package com.nitido.app

import android.content.Context
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** Connects [CaptureQueue] and the listener with `NativeCapture` in Dart. */
object CaptureChannel {
    private const val CHANNEL_NAME = "com.nitido.capture/listener"

    private var messenger: BinaryMessenger? = null
    private var channel: MethodChannel? = null

    fun register(context: Context, messenger: BinaryMessenger) {
        this.messenger = messenger
        channel = MethodChannel(messenger, CHANNEL_NAME).apply {
            setMethodCallHandler { call, result ->
                try {
                    result.success(handle(context, call))
                } catch (e: NoSuchMethodException) {
                    result.notImplemented()
                } catch (e: Exception) {
                    result.error("CAPTURE_ERROR", e.javaClass.simpleName, null)
                }
            }
        }
    }

    fun unregister(messenger: BinaryMessenger) {
        if (this.messenger !== messenger) return
        channel?.setMethodCallHandler(null)
        channel = null
        this.messenger = null
    }

    /**
     * Tells that the queue or the listener have changed. Returns false if the app
     * is not running: it will look at them when it starts.
     */
    fun notifyDart(): Boolean {
        val channel = channel ?: return false
        channel.invokeMethod("onChanged", null)
        return true
    }

    private fun handle(context: Context, call: MethodCall): Any? {
        val queue = CaptureQueue.get(context)

        return when (call.method) {
            "configure" -> {
                val packages = call.argument<List<String>>("packages").orEmpty().toSet()
                val smsSenders = call.argument<List<String>>("smsSenders").orEmpty().toSet()

                CaptureSettings(context).save(packages, smsSenders)
                if (packages.isEmpty() && smsSenders.isEmpty()) {
                    queue.clearPending()
                } else {
                    // Also when nothing has changed: maybe one could not be saved
                    BankNotificationListener.current?.readActiveNotifications()
                }
                null
            }
            "pending" -> queue.pending()
            "acknowledge" -> {
                queue.acknowledge(call.argument<List<Number>>("ids").orEmpty().map { it.toLong() })
                null
            }
            "failed" -> {
                queue.markFailed(call.argument<List<Number>>("ids").orEmpty().map { it.toLong() })
                null
            }
            "status" -> mapOf(
                "isGranted" to BankNotificationListener.isGranted(context),
                "isConnected" to (BankNotificationListener.current != null),
                "lastEventAt" to queue.lastEventAt(),
            )
            "reconnect" -> {
                BankNotificationListener.reconnect(context)
                null
            }
            else -> throw NoSuchMethodException()
        }
    }
}
