package com.pulsetap.app.service

import android.accessibilityservice.AccessibilityService
import android.content.Intent
import android.view.accessibility.AccessibilityEvent
import com.pulsetap.app.models.NativeScript
import com.pulsetap.app.overlay.OverlayController
import org.json.JSONObject

class PulseTapAccessibilityService : AccessibilityService() {

    private lateinit var overlayController: OverlayController
    private lateinit var gestureRunner: GestureRunner
    private var lastStateEmitMs: Long = 0L
    private var lastEmittedRunning: Boolean? = null
    private var lastEmittedPaused: Boolean? = null
    private var lastEmittedOverlay: Boolean? = null

    override fun onServiceConnected() {
        super.onServiceConnected()
        instance = this

        gestureRunner = GestureRunner(
            onStateChanged = { running, paused, cycles, stepIdx ->
                overlayController.setRunningState(running, paused)
                emitState(running, paused, cycles, stepIdx)
            },
            onLog = { level, message ->
                ServiceEventBus.emit(
                    "execution_log",
                    JSONObject().apply {
                        put("level", level)
                        put("message", message)
                        put("scriptId", overlayController.getScript()?.id ?: "")
                        put("scriptName", overlayController.getScript()?.name ?: "")
                    }
                )
            }
        )

        overlayController = OverlayController(
            context = this,
            onToggleRun = { toggleExecution() },
            onSaveScript = { script ->
                ServiceEventBus.emit("script_updated", script.toJson())
            },
            onCloseOverlay = { hideOverlay() },
            onScriptMutated = { script ->
                ServiceEventBus.emit("script_updated", script.toJson())
            }
        )

        emitState(false, false, 0, -1)
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        // Phase 1 focuses on explicit gesture dispatch; Phase 2 can inspect window events.
    }

    override fun onInterrupt() {
        stopExecution()
    }

    override fun onUnbind(intent: Intent?): Boolean {
        teardown()
        return super.onUnbind(intent)
    }

    override fun onDestroy() {
        teardown()
        super.onDestroy()
    }

    fun showOverlay(script: NativeScript) {
        gestureRunner.stop(emitLog = false)
        overlayController.show(script)
        emitState(false, false, 0, -1)
    }

    fun hideOverlay() {
        gestureRunner.stop()
        overlayController.hide()
        emitState(false, false, gestureRunner.completedCycles, -1)
    }

    fun startExecution() {
        val script = overlayController.getScript() ?: return
        val metrics = resources.displayMetrics
        gestureRunner.start(this, script, metrics.widthPixels, metrics.heightPixels)
    }

    fun pauseExecution() {
        gestureRunner.pause()
    }

    fun stopExecution() {
        gestureRunner.stop()
    }

    fun toggleExecution() {
        if (gestureRunner.isRunning && !gestureRunner.isPaused) {
            pauseExecution()
        } else {
            startExecution()
        }
    }

    fun getCurrentScriptJson(): String? = overlayController.getScript()?.toJsonString()

    fun currentStateJson(): JSONObject = JSONObject().apply {
        put("accessibilityConnected", true)
        put("overlayVisible", overlayController.isShowing)
        put("isRunning", gestureRunner.isRunning && !gestureRunner.isPaused)
        put("isPaused", gestureRunner.isPaused)
        put("completedCycles", gestureRunner.completedCycles)
        put("activeStepIndex", gestureRunner.activeStepIndex)
    }

    private fun emitState(
        running: Boolean,
        paused: Boolean,
        cycles: Int,
        stepIdx: Int,
        force: Boolean = false
    ) {
        val isActiveRunning = running && !paused
        val overlayVisible = ::overlayController.isInitialized && overlayController.isShowing
        val now = System.currentTimeMillis()
        val transitionChanged = isActiveRunning != lastEmittedRunning ||
            paused != lastEmittedPaused ||
            overlayVisible != lastEmittedOverlay

        if (!force && !transitionChanged && (now - lastStateEmitMs) < STATE_EMIT_INTERVAL_MS) {
            return
        }

        lastStateEmitMs = now
        lastEmittedRunning = isActiveRunning
        lastEmittedPaused = paused
        lastEmittedOverlay = overlayVisible

        ServiceEventBus.emit(
            "service_state",
            JSONObject().apply {
                put("accessibilityConnected", instance != null)
                put("overlayVisible", overlayVisible)
                put("isRunning", isActiveRunning)
                put("isPaused", paused)
                put("completedCycles", cycles)
                put("activeStepIndex", stepIdx)
            }
        )
    }

    private fun teardown() {
        if (::gestureRunner.isInitialized) {
            gestureRunner.destroy()
        }
        if (::overlayController.isInitialized) {
            overlayController.hide()
        }
        instance = null
        ServiceEventBus.emit(
            "service_state",
            JSONObject().apply {
                put("accessibilityConnected", false)
                put("overlayVisible", false)
                put("isRunning", false)
                put("isPaused", false)
                put("completedCycles", 0)
                put("activeStepIndex", -1)
            }
        )
    }

    companion object {
        private const val STATE_EMIT_INTERVAL_MS = 300L

        @Volatile
        var instance: PulseTapAccessibilityService? = null
            private set
    }
}
