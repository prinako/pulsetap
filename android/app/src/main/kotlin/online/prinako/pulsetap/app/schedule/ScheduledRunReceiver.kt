package online.prinako.pulsetap.app.schedule

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import online.prinako.pulsetap.app.models.NativeAutomationStore
import online.prinako.pulsetap.app.service.PulseTapAccessibilityService
import online.prinako.pulsetap.app.service.ServiceEventBus
import org.json.JSONObject

class ScheduledRunReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val scheduleId = intent.getStringExtra(ScheduleManager.EXTRA_SCHEDULE_ID).orEmpty()
        val scriptId = intent.getStringExtra(ScheduleManager.EXTRA_SCRIPT_ID).orEmpty()
        val scheduleName = intent.getStringExtra(ScheduleManager.EXTRA_SCHEDULE_NAME).orEmpty()
        val autoStart = intent.getBooleanExtra(ScheduleManager.EXTRA_AUTO_START, true)

        if (scheduleId.isNotBlank()) {
            ScheduleManager.armSingleIfRepeating(context, scheduleId)
        }

        val script = NativeAutomationStore.findScriptById(context, scriptId)
        val svc = PulseTapAccessibilityService.instance
        if (script == null || svc == null) {
            ServiceEventBus.emit(
                "execution_log",
                JSONObject().apply {
                    put("level", "warn")
                    put(
                        "message",
                        "Scheduled run '$scheduleName' skipped (service or script unavailable)."
                    )
                    put("scriptId", scriptId)
                    put("scriptName", scheduleName)
                }
            )
            return
        }

        svc.showOverlay(script)
        if (autoStart) {
            svc.startExecution()
        }
        ServiceEventBus.emit(
            "execution_log",
            JSONObject().apply {
                put("level", "info")
                put("message", "Scheduled run '$scheduleName' triggered.")
                put("scriptId", script.id)
                put("scriptName", script.name)
            }
        )
    }
}
