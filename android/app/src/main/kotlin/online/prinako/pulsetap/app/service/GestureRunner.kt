package online.prinako.pulsetap.app.service

import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.GestureDescription
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Path
import online.prinako.pulsetap.app.models.NativeScript
import online.prinako.pulsetap.app.models.NativeStep
import online.prinako.pulsetap.app.models.StopCondition
import online.prinako.pulsetap.app.vision.VisionNative
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.delay
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch
import kotlinx.coroutines.suspendCancellableCoroutine
import kotlin.coroutines.resume
import kotlin.math.cos
import kotlin.math.sin
import kotlin.random.Random

class GestureRunner(
    private val onStateChanged: (isRunning: Boolean, isPaused: Boolean, completedCycles: Int, activeStepIndex: Int) -> Unit,
    private val onLog: (level: String, message: String) -> Unit
) {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Default)
    private var runnerJob: Job? = null

    @Volatile
    var isRunning: Boolean = false
        private set

    @Volatile
    var isPaused: Boolean = false
        private set

    @Volatile
    var completedCycles: Int = 0
        private set

    @Volatile
    var activeStepIndex: Int = -1
        private set

    fun start(
        service: AccessibilityService,
        script: NativeScript,
        screenWidth: Int,
        screenHeight: Int
    ) {
        if (script.steps.isEmpty()) {
            onLog("warn", "Cannot start '${script.name}': script has no targets.")
            return
        }

        if (isRunning && isPaused) {
            isPaused = false
            onStateChanged(true, false, completedCycles, activeStepIndex)
            onLog("info", "Resumed '${script.name}'.")
            return
        }

        stop(emitLog = false)

        isRunning = true
        isPaused = false
        completedCycles = 0
        activeStepIndex = -1
        val startTimeMs = System.currentTimeMillis()
        onStateChanged(true, false, 0, -1)
        onLog("info", "Started '${script.name}' (${script.steps.size} target(s)).")

        val stepsSnapshot = script.steps.toList()
        if (stepsSnapshot.isEmpty()) return

        runnerJob = scope.launch {
            val templateCache = HashMap<String, Bitmap>()
            try {
                var stepIdx = 0
                while (isActive && isRunning) {
                    if (shouldStop(script.stopCondition, completedCycles, startTimeMs)) {
                        onLog("info", "Stop condition reached after $completedCycles cycle(s).")
                        break
                    }

                    while (isPaused && isActive && isRunning) {
                        delay(50L)
                    }
                    if (!isActive || !isRunning) break

                    val step = stepsSnapshot[stepIdx]
                    activeStepIndex = stepIdx
                    onStateChanged(true, false, completedCycles, stepIdx)

                    val nextIndex = executeStep(
                        service = service,
                        step = step,
                        currentIndex = stepIdx,
                        totalSteps = stepsSnapshot.size,
                        screenWidth = screenWidth,
                        screenHeight = screenHeight,
                        templateCache = templateCache
                    )

                    if (nextIndex == STOP_SIGNAL) {
                        onLog("info", "Stopped by step #${stepIdx + 1} branch rule.")
                        break
                    }

                    if (nextIndex >= stepsSnapshot.size || nextIndex < 0) {
                        completedCycles += 1
                        stepIdx = 0
                        onStateChanged(true, isPaused, completedCycles, activeStepIndex)
                    } else {
                        if (nextIndex <= stepIdx) {
                            completedCycles += 1
                        }
                        stepIdx = nextIndex
                    }
                }
            } catch (_: CancellationException) {
                // Normal cancellation
            } catch (e: Exception) {
                onLog("error", "Execution error: ${e.message ?: "unknown"}")
            } finally {
                templateCache.values.forEach { bmp ->
                    if (!bmp.isRecycled) bmp.recycle()
                }
                templateCache.clear()
                val cycles = completedCycles
                isRunning = false
                isPaused = false
                activeStepIndex = -1
                onStateChanged(false, false, cycles, -1)
            }
        }
    }

    private suspend fun executeStep(
        service: AccessibilityService,
        step: NativeStep,
        currentIndex: Int,
        totalSteps: Int,
        screenWidth: Int,
        screenHeight: Int,
        templateCache: MutableMap<String, Bitmap>
    ): Int {
        when (step.type) {
            NativeStep.TYPE_COLOR_MATCH -> {
                val matched = pollForColor(step)
                if (matched) {
                    dispatchTapAt(service, step.x, step.y, step, screenWidth, screenHeight)
                    if (step.delayAfterMs > 0) delay(step.delayAfterMs)
                    val jump = step.onMatchStepIndex
                    return if (jump != null && jump in 0 until totalSteps) jump else currentIndex + 1
                }
                return handleMiss(step, currentIndex, totalSteps)
            }

            NativeStep.TYPE_IMAGE_MATCH -> {
                val match = pollForTemplate(step, templateCache)
                if (match != null) {
                    dispatchTapAt(service, match.first, match.second, step, screenWidth, screenHeight)
                    if (step.delayAfterMs > 0) delay(step.delayAfterMs)
                    val jump = step.onMatchStepIndex
                    return if (jump != null && jump in 0 until totalSteps) jump else currentIndex + 1
                }
                return handleMiss(step, currentIndex, totalSteps)
            }

            else -> {
                val repeats = step.repeatCount.coerceAtLeast(1)
                for (r in 0 until repeats) {
                    if (!isRunning) break
                    while (isPaused && isRunning) {
                        delay(50L)
                    }
                    if (!isRunning) break

                    val gesture = buildGesture(step, screenWidth, screenHeight)
                    dispatchGestureSuspend(service, gesture)

                    if (step.delayAfterMs > 0) {
                        delay(step.delayAfterMs)
                    }
                }
                val jump = step.onMatchStepIndex
                return if (jump != null && jump in 0 until totalSteps) jump else currentIndex + 1
            }
        }
    }

    private fun handleMiss(step: NativeStep, currentIndex: Int, totalSteps: Int): Int {
        return when (step.onMissAction) {
            NativeStep.MISS_STOP -> STOP_SIGNAL
            NativeStep.MISS_JUMP -> {
                val jump = step.onMissStepIndex
                if (jump != null && jump in 0 until totalSteps) jump else currentIndex + 1
            }
            NativeStep.MISS_WAIT -> currentIndex
            else -> currentIndex + 1
        }
    }

    private suspend fun pollForColor(step: NativeStep): Boolean {
        val targetArgb = step.targetColorArgb ?: return false
        val capture = ScreenCaptureService.instance
        if (capture == null) {
            onLog("warn", "Color match skipped: screen capture is not active.")
            return false
        }

        val deadline = System.currentTimeMillis() + step.timeoutMs
        while (isRunning && System.currentTimeMillis() <= deadline) {
            while (isPaused && isRunning) delay(50L)
            if (!isRunning) return false

            val frame = capture.captureLatestFrame()
            if (frame != null) {
                val ok = try {
                    VisionNative.matchColor(
                        frame,
                        step.x.toInt(),
                        step.y.toInt(),
                        targetArgb,
                        step.colorTolerance
                    )
                } finally {
                    frame.recycle()
                }
                if (ok) return true
            }
            delay(150L)
        }
        return false
    }

    private suspend fun pollForTemplate(
        step: NativeStep,
        templateCache: MutableMap<String, Bitmap>
    ): Pair<Float, Float>? {
        if (step.templateImagePath.isBlank()) {
            onLog("warn", "Image match skipped: no template image configured.")
            return null
        }
        val capture = ScreenCaptureService.instance
        if (capture == null) {
            onLog("warn", "Image match skipped: screen capture is not active.")
            return null
        }
        val template = templateCache.getOrPut(step.templateImagePath) {
            BitmapFactory.decodeFile(step.templateImagePath) ?: run {
                onLog("error", "Could not decode template: ${step.templateImagePath}")
                return null
            }
        }

        val deadline = System.currentTimeMillis() + step.timeoutMs
        while (isRunning && System.currentTimeMillis() <= deadline) {
            while (isPaused && isRunning) delay(50L)
            if (!isRunning) return null

            val frame = capture.captureLatestFrame()
            if (frame != null) {
                val hit = try {
                    VisionNative.findTemplate(frame, template, step.matchThreshold)
                } finally {
                    frame.recycle()
                }
                if (hit != null) {
                    return hit.centerX to hit.centerY
                }
            }
            delay(200L)
        }
        return null
    }

    private suspend fun dispatchTapAt(
        service: AccessibilityService,
        x: Float,
        y: Float,
        step: NativeStep,
        screenWidth: Int,
        screenHeight: Int
    ) {
        val (jx, jy) = randomOffset(step.randomRadiusPx)
        val maxX = (screenWidth - 1).coerceAtLeast(1).toFloat()
        val maxY = (screenHeight - 1).coerceAtLeast(1).toFloat()
        val path = Path().apply {
            moveTo((x + jx).coerceIn(0f, maxX), (y + jy).coerceIn(0f, maxY))
        }
        val duration = step.durationMs.takeIf { it > 0 } ?: 50L
        val gesture = GestureDescription.Builder()
            .addStroke(GestureDescription.StrokeDescription(path, 0L, duration))
            .build()
        dispatchGestureSuspend(service, gesture)
    }

    fun pause() {
        if (isRunning && !isPaused) {
            isPaused = true
            onStateChanged(true, true, completedCycles, activeStepIndex)
            onLog("info", "Paused execution at cycle $completedCycles.")
        }
    }

    fun stop(emitLog: Boolean = true) {
        val wasRunning = isRunning
        isRunning = false
        isPaused = false
        runnerJob?.cancel()
        runnerJob = null
        activeStepIndex = -1
        onStateChanged(false, false, completedCycles, -1)
        if (emitLog && wasRunning) {
            onLog("info", "Stopped execution after $completedCycles cycle(s).")
        }
    }

    fun destroy() {
        stop(emitLog = false)
        scope.cancel()
    }

    private fun shouldStop(
        condition: StopCondition,
        cycles: Int,
        startTimeMs: Long
    ): Boolean = when (condition.mode) {
        StopCondition.MODE_CYCLES -> cycles >= condition.maxCycles
        StopCondition.MODE_DURATION -> (System.currentTimeMillis() - startTimeMs) >= condition.maxDurationMs
        else -> false
    }

    private fun buildGesture(
        step: NativeStep,
        screenWidth: Int,
        screenHeight: Int
    ): GestureDescription {
        val (jx, jy) = randomOffset(step.randomRadiusPx)
        val maxX = (screenWidth - 1).coerceAtLeast(1).toFloat()
        val maxY = (screenHeight - 1).coerceAtLeast(1).toFloat()

        if (step.type == NativeStep.TYPE_PINCH) {
            val x1 = (step.x + jx).coerceIn(0f, maxX)
            val y1 = (step.y + jy).coerceIn(0f, maxY)
            val x2 = (step.endX + jx).coerceIn(0f, maxX)
            val y2 = (step.endY + jy).coerceIn(0f, maxY)
            val midX = (x1 + x2) / 2f
            val midY = (y1 + y2) / 2f
            val duration = step.durationMs.takeIf { it > 0 } ?: 350L
            val p1 = Path().apply {
                moveTo(x1, y1)
                lineTo(midX, midY)
            }
            val p2 = Path().apply {
                moveTo(x2, y2)
                lineTo(midX, midY)
            }
            return GestureDescription.Builder()
                .addStroke(GestureDescription.StrokeDescription(p1, 0L, duration))
                .addStroke(GestureDescription.StrokeDescription(p2, 0L, duration))
                .build()
        }

        val startX = (step.x + jx).coerceIn(0f, maxX)
        val startY = (step.y + jy).coerceIn(0f, maxY)
        val path = Path().apply {
            moveTo(startX, startY)
            if (step.type == NativeStep.TYPE_SWIPE) {
                val endX = (step.endX + jx).coerceIn(0f, maxX)
                val endY = (step.endY + jy).coerceIn(0f, maxY)
                lineTo(endX, endY)
            }
        }

        val defaultDuration = if (step.type == NativeStep.TYPE_SWIPE) 300L else 50L
        val duration = step.durationMs.takeIf { it > 0 } ?: defaultDuration
        val stroke = GestureDescription.StrokeDescription(path, 0L, duration)
        return GestureDescription.Builder().addStroke(stroke).build()
    }

    private fun randomOffset(radiusPx: Float): Pair<Float, Float> {
        if (radiusPx <= 0f) return 0f to 0f
        val angle = Random.nextDouble(0.0, Math.PI * 2.0)
        val r = Random.nextDouble(0.0, radiusPx.toDouble())
        return (cos(angle) * r).toFloat() to (sin(angle) * r).toFloat()
    }

    private suspend fun dispatchGestureSuspend(
        service: AccessibilityService,
        gesture: GestureDescription
    ): Boolean = suspendCancellableCoroutine { cont ->
        val dispatched = service.dispatchGesture(
            gesture,
            object : AccessibilityService.GestureResultCallback() {
                override fun onCompleted(gestureDescription: GestureDescription?) {
                    if (cont.isActive) cont.resume(true)
                }

                override fun onCancelled(gestureDescription: GestureDescription?) {
                    if (cont.isActive) cont.resume(false)
                }
            },
            null
        )
        if (!dispatched && cont.isActive) {
            cont.resume(false)
        }
    }

    companion object {
        private const val STOP_SIGNAL = -999
    }
}
