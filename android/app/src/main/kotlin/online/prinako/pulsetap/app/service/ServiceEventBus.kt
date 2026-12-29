package online.prinako.pulsetap.app.service

import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.EventChannel
import org.json.JSONObject

object ServiceEventBus {
    private val mainHandler = Handler(Looper.getMainLooper())
    @Volatile
    private var eventSink: EventChannel.EventSink? = null

    fun attachSink(sink: EventChannel.EventSink?) {
        eventSink = sink
    }

    fun emit(type: String, payload: JSONObject) {
        val envelope = JSONObject().apply {
            put("type", type)
            put("timestampMs", System.currentTimeMillis())
            put("payload", payload)
        }.toString()

        mainHandler.post {
            try {
                eventSink?.success(envelope)
            } catch (_: Exception) {
                // Sink may have been detached between post and execution
            }
        }
    }
}
