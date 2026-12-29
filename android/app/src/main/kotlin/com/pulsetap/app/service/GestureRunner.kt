package com.pulsetap.app.service

import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.GestureDescription
import android.graphics.Path
import com.pulsetap.app.models.NativeScript
import com.pulsetap.app.models.NativeStep
import com.pulsetap.app.models.StopCondition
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
            try {
                while (isActive && isRunning) {
                    if (shouldStop(script.stopCondition, completedCycles, startTimeMs)) {
                        onLog("info", "Stop condition reached after $completedCycles cycle(s).")
                        break
                    }

                    for ((index, step) in stepsSnapshot.withIndex()) {
                        if (!isActive || !isRunning) break
                        while (isPaused && isActive && isRunning) {
                            delay(50L)
                        }
                        if (!isActive || !isRunning) break

                        activeStepIndex = index
                        onStateChanged(true, false, completedCycles, index)

                        val repeats = step.repeatCount.coerceAtLeast(1)
                        for (r in 0 until repeats) {
                            if (!isActive || !isRunning) break
                            while (isPaused && isActive && isRunning) {
                                delay(50L)
                            }
                            if (!isActive || !isRunning) break

                            val gesture = buildGesture(step, screenWidth, screenHeight)
                            dispatchGestureSuspend(service, gesture)

                            if (step.delayAfterMs > 0) {
                                delay(step.delayAfterMs)
                            }
                        }

                        if (shouldStop(script.stopCondition, completedCycles, startTimeMs)) {
                            break
                        }
                    }

                    if (isActive && isRunning) {
                        completedCycles += 1
                        onStateChanged(true, isPaused, completedCycles, activeStepIndex)
                    }
                }
            } catch (_: CancellationException) {
                // Normal cancellation
            } catch (e: Exception) {
                onLog("error", "Execution error: ${e.message ?: "unknown"}")
            } finally {
                val cycles = completedCycles
                isRunning = false
                isPaused = false
                activeStepIndex = -1
                onStateChanged(false, false, cycles, -1)
            }
        }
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
}
