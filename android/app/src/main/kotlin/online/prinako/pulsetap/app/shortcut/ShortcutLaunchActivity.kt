package online.prinako.pulsetap.app.shortcut

import android.app.Activity
import android.os.Bundle
import android.widget.Toast
import online.prinako.pulsetap.app.models.NativeAutomationStore
import online.prinako.pulsetap.app.service.PulseTapAccessibilityService

class ShortcutLaunchActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val scriptId = intent?.getStringExtra(EXTRA_SCRIPT_ID).orEmpty()
        val script = NativeAutomationStore.findScriptById(this, scriptId)
        val svc = PulseTapAccessibilityService.instance

        if (svc == null) {
            Toast.makeText(
                this,
                "Enable PulseTap Accessibility Service first.",
                Toast.LENGTH_SHORT
            ).show()
        } else if (script == null) {
            Toast.makeText(this, "Script not found.", Toast.LENGTH_SHORT).show()
        } else {
            svc.showOverlay(script)
        }
        finish()
    }

    companion object {
        const val ACTION_RUN_SHORTCUT = "online.prinako.pulsetap.app.ACTION_RUN_SHORTCUT"
        const val EXTRA_SCRIPT_ID = "script_id"
    }
}
