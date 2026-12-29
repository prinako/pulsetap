package online.prinako.pulsetap.app.service

import android.app.Notification
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import online.prinako.pulsetap.app.models.NativeAutomationStore
import org.json.JSONObject
import java.util.concurrent.ConcurrentHashMap

class PulseTapNotificationListenerService : NotificationListenerService() {

    private val lastTriggerByRule = ConcurrentHashMap<String, Long>()

    override fun onListenerConnected() {
        super.onListenerConnected()
        isConnected = true
    }

    override fun onListenerDisconnected() {
        isConnected = false
        super.onListenerDisconnected()
    }

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        if (sbn == null) return
        val pkg = sbn.packageName ?: return
        if (pkg == packageName) return

        val extras = sbn.notification?.extras
        val title = extras?.getCharSequence(Notification.EXTRA_TITLE)?.toString().orEmpty()
        val text = extras?.getCharSequence(Notification.EXTRA_TEXT)?.toString().orEmpty()

        val rules = NativeAutomationStore.loadNotificationRules(this)
        val now = System.currentTimeMillis()

        for (rule in rules) {
            if (!rule.enabled || rule.scriptId.isBlank()) continue
            if (rule.packageFilter.isNotBlank() &&
                !pkg.equals(rule.packageFilter, ignoreCase = true)
            ) {
                continue
            }
            if (rule.titleContains.isNotBlank() &&
                !title.contains(rule.titleContains, ignoreCase = true)
            ) {
                continue
            }
            if (rule.textContains.isNotBlank() &&
                !text.contains(rule.textContains, ignoreCase = true)
            ) {
                continue
            }

            val lastTime = lastTriggerByRule[rule.id] ?: 0L
            if (now - lastTime < rule.cooldownMs) continue

            val script = NativeAutomationStore.findScriptById(this, rule.scriptId) ?: continue
            val svc = PulseTapAccessibilityService.instance ?: continue

            lastTriggerByRule[rule.id] = now
            svc.showOverlay(script)
            svc.startExecution()

            ServiceEventBus.emit(
                "execution_log",
                JSONObject().apply {
                    put("level", "info")
                    put("message", "Notification trigger '${rule.name}' fired from $pkg.")
                    put("scriptId", script.id)
                    put("scriptName", script.name)
                }
            )
            break
        }
    }

    companion object {
        @Volatile
        var isConnected: Boolean = false
            private set
    }
}
