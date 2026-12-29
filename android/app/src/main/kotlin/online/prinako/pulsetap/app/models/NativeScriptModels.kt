package online.prinako.pulsetap.app.models

import org.json.JSONArray
import org.json.JSONObject
import java.util.UUID

data class NativeStep(
    val id: String = UUID.randomUUID().toString(),
    val type: String = TYPE_TAP,
    var x: Float = 500f,
    var y: Float = 800f,
    var endX: Float = 500f,
    var endY: Float = 400f,
    var delayAfterMs: Long = 300L,
    var durationMs: Long = 50L,
    var randomRadiusPx: Float = 0f,
    var repeatCount: Int = 1,
    var targetColorArgb: Int? = null,
    var colorTolerance: Int = 20,
    var templateImagePath: String = "",
    var matchThreshold: Float = 0.85f,
    var timeoutMs: Long = 5000L,
    var onMatchStepIndex: Int? = null,
    var onMissAction: String = MISS_SKIP,
    var onMissStepIndex: Int? = null
) {
    fun toJson(): JSONObject = JSONObject().apply {
        put("id", id)
        put("type", type)
        put("x", x.toDouble())
        put("y", y.toDouble())
        put("endX", endX.toDouble())
        put("endY", endY.toDouble())
        put("delayAfterMs", delayAfterMs)
        put("durationMs", durationMs)
        put("randomRadiusPx", randomRadiusPx.toDouble())
        put("repeatCount", repeatCount)
        if (targetColorArgb != null) put("targetColorArgb", targetColorArgb)
        put("colorTolerance", colorTolerance)
        put("templateImagePath", templateImagePath)
        put("matchThreshold", matchThreshold.toDouble())
        put("timeoutMs", timeoutMs)
        if (onMatchStepIndex != null) put("onMatchStepIndex", onMatchStepIndex)
        put("onMissAction", onMissAction)
        if (onMissStepIndex != null) put("onMissStepIndex", onMissStepIndex)
    }

    companion object {
        const val TYPE_TAP = "tap"
        const val TYPE_SWIPE = "swipe"
        const val TYPE_PINCH = "pinch"
        const val TYPE_COLOR_MATCH = "color_match"
        const val TYPE_IMAGE_MATCH = "image_match"

        const val MISS_WAIT = "wait"
        const val MISS_SKIP = "skip"
        const val MISS_JUMP = "jump"
        const val MISS_STOP = "stop"

        fun fromJson(obj: JSONObject): NativeStep = NativeStep(
            id = obj.optString("id", UUID.randomUUID().toString()),
            type = obj.optString("type", TYPE_TAP),
            x = obj.optDouble("x", 500.0).toFloat(),
            y = obj.optDouble("y", 800.0).toFloat(),
            endX = obj.optDouble("endX", 500.0).toFloat(),
            endY = obj.optDouble("endY", 400.0).toFloat(),
            delayAfterMs = obj.optLong("delayAfterMs", 300L).coerceAtLeast(10L),
            durationMs = obj.optLong("durationMs", 50L).coerceAtLeast(1L),
            randomRadiusPx = obj.optDouble("randomRadiusPx", 0.0).toFloat().coerceAtLeast(0f),
            repeatCount = obj.optInt("repeatCount", 1).coerceAtLeast(1),
            targetColorArgb = if (obj.has("targetColorArgb") && !obj.isNull("targetColorArgb")) {
                obj.optInt("targetColorArgb")
            } else {
                null
            },
            colorTolerance = obj.optInt("colorTolerance", 20).coerceIn(0, 255),
            templateImagePath = obj.optString("templateImagePath", ""),
            matchThreshold = obj.optDouble("matchThreshold", 0.85).toFloat().coerceIn(0.3f, 0.99f),
            timeoutMs = obj.optLong("timeoutMs", 5000L).coerceIn(200L, 120_000L),
            onMatchStepIndex = if (obj.has("onMatchStepIndex") && !obj.isNull("onMatchStepIndex")) {
                obj.optInt("onMatchStepIndex")
            } else {
                null
            },
            onMissAction = obj.optString("onMissAction", MISS_SKIP),
            onMissStepIndex = if (obj.has("onMissStepIndex") && !obj.isNull("onMissStepIndex")) {
                obj.optInt("onMissStepIndex")
            } else {
                null
            }
        )
    }
}

data class StopCondition(
    val mode: String = MODE_INFINITE,
    val maxCycles: Int = 10,
    val maxDurationMs: Long = 60_000L
) {
    fun toJson(): JSONObject = JSONObject().apply {
        put("mode", mode)
        put("maxCycles", maxCycles)
        put("maxDurationMs", maxDurationMs)
    }

    companion object {
        const val MODE_INFINITE = "infinite"
        const val MODE_CYCLES = "cycles"
        const val MODE_DURATION = "duration_ms"

        fun fromJson(obj: JSONObject?): StopCondition {
            if (obj == null) return StopCondition()
            return StopCondition(
                mode = obj.optString("mode", MODE_INFINITE),
                maxCycles = obj.optInt("maxCycles", 10).coerceAtLeast(1),
                maxDurationMs = obj.optLong("maxDurationMs", 60_000L).coerceAtLeast(1000L)
            )
        }
    }
}

data class NativeScript(
    val id: String = UUID.randomUUID().toString(),
    var name: String = "Quick Script",
    var mode: String = MODE_MULTI,
    val steps: MutableList<NativeStep> = mutableListOf(),
    var stopCondition: StopCondition = StopCondition(),
    var markerSizeDp: Int = 44,
    var markerOpacity: Float = 0.85f,
    var folder: String = "",
    var overlayBarX: Int = -1,
    var overlayBarY: Int = -1
) {
    fun toJson(): JSONObject = JSONObject().apply {
        put("id", id)
        put("name", name)
        put("mode", mode)
        put("steps", JSONArray().apply {
            steps.forEach { put(it.toJson()) }
        })
        put("stopCondition", stopCondition.toJson())
        put("markerSizeDp", markerSizeDp)
        put("markerOpacity", markerOpacity.toDouble())
        put("folder", folder)
        put("overlayBarX", overlayBarX)
        put("overlayBarY", overlayBarY)
    }

    fun toJsonString(): String = toJson().toString()

    companion object {
        const val MODE_SINGLE = "single"
        const val MODE_MULTI = "multi"

        fun fromJsonString(json: String): NativeScript {
            val obj = JSONObject(json)
            val stepsArr = obj.optJSONArray("steps") ?: JSONArray()
            val steps = mutableListOf<NativeStep>()
            for (i in 0 until stepsArr.length()) {
                steps.add(NativeStep.fromJson(stepsArr.getJSONObject(i)))
            }
            return NativeScript(
                id = obj.optString("id", UUID.randomUUID().toString()),
                name = obj.optString("name", "Quick Script"),
                mode = obj.optString("mode", MODE_MULTI),
                steps = steps,
                stopCondition = StopCondition.fromJson(obj.optJSONObject("stopCondition")),
                markerSizeDp = obj.optInt("markerSizeDp", 44).coerceIn(28, 72),
                markerOpacity = obj.optDouble("markerOpacity", 0.85).toFloat().coerceIn(0.3f, 1.0f),
                folder = obj.optString("folder", ""),
                overlayBarX = obj.optInt("overlayBarX", -1),
                overlayBarY = obj.optInt("overlayBarY", -1)
            )
        }
    }
}
