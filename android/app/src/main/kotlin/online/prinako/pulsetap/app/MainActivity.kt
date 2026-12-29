package online.prinako.pulsetap.app

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.media.projection.MediaProjectionManager
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.core.content.pm.ShortcutInfoCompat
import androidx.core.content.pm.ShortcutManagerCompat
import androidx.core.graphics.drawable.IconCompat
import online.prinako.pulsetap.app.models.NativeAutomationStore
import online.prinako.pulsetap.app.models.NativeScript
import online.prinako.pulsetap.app.schedule.ScheduleManager
import online.prinako.pulsetap.app.service.PulseTapAccessibilityService
import online.prinako.pulsetap.app.service.PulseTapNotificationListenerService
import online.prinako.pulsetap.app.service.ScreenCaptureService
import online.prinako.pulsetap.app.service.ServiceEventBus
import online.prinako.pulsetap.app.shortcut.ShortcutLaunchActivity
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val controlChannelName = "online.prinako.pulsetap.app/control"
    private val eventChannelName = "online.prinako.pulsetap.app/events"
    private val notificationRequestCode = 1001
    private val screenCaptureRequestCode = 1002

    private var pendingCaptureResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, controlChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "checkPermissions" -> {
                        result.success(buildPermissionMap())
                    }
                    "openAccessibilitySettings" -> {
                        startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS).apply {
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        })
                        result.success(true)
                    }
                    "openOverlaySettings" -> {
                        val intent = Intent(
                            Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                            Uri.parse("package:$packageName")
                        ).apply { addFlags(Intent.FLAG_ACTIVITY_NEW_TASK) }
                        startActivity(intent)
                        result.success(true)
                    }
                    "openNotificationListenerSettings" -> {
                        startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS).apply {
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        })
                        result.success(true)
                    }
                    "openExactAlarmSettings" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                            val intent = Intent(
                                Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM,
                                Uri.parse("package:$packageName")
                            ).apply { addFlags(Intent.FLAG_ACTIVITY_NEW_TASK) }
                            startActivity(intent)
                        }
                        result.success(true)
                    }
                    "requestNotificationPermission" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            ActivityCompat.requestPermissions(
                                this,
                                arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                                notificationRequestCode
                            )
                        }
                        result.success(true)
                    }
                    "requestIgnoreBatteryOptimization" -> {
                        val intent = Intent(
                            Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
                            Uri.parse("package:$packageName")
                        ).apply { addFlags(Intent.FLAG_ACTIVITY_NEW_TASK) }
                        try {
                            startActivity(intent)
                        } catch (_: Exception) {
                            startActivity(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
                        }
                        result.success(true)
                    }
                    "requestScreenCapture" -> {
                        if (ScreenCaptureService.isRunning) {
                            result.success(true)
                            return@setMethodCallHandler
                        }
                        val mgr = getSystemService(Context.MEDIA_PROJECTION_SERVICE) as MediaProjectionManager
                        pendingCaptureResult = result
                        @Suppress("DEPRECATION")
                        startActivityForResult(mgr.createScreenCaptureIntent(), screenCaptureRequestCode)
                    }
                    "stopScreenCapture" -> {
                        val stopIntent = Intent(this, ScreenCaptureService::class.java).apply {
                            action = ScreenCaptureService.ACTION_STOP
                        }
                        startService(stopIntent)
                        result.success(true)
                    }
                    "captureTemplateRegion" -> {
                        val svc = ScreenCaptureService.instance
                        if (svc == null) {
                            result.error("CAPTURE_INACTIVE", "Start Screen Capture first.", null)
                            return@setMethodCallHandler
                        }
                        val x = call.argument<Int>("x") ?: 0
                        val y = call.argument<Int>("y") ?: 0
                        val w = call.argument<Int>("w") ?: 120
                        val h = call.argument<Int>("h") ?: 120
                        val outPath = call.argument<String>("outPath").orEmpty()
                        val ok = outPath.isNotBlank() && svc.captureRegionToFile(x, y, w, h, outPath)
                        result.success(ok)
                    }
                    "syncScripts" -> {
                        val json = call.argument<String>("scriptsJson").orEmpty()
                        NativeAutomationStore.saveScriptsMap(this, json)
                        result.success(true)
                    }
                    "syncNotificationRules" -> {
                        val json = call.argument<String>("rulesJson").orEmpty()
                        NativeAutomationStore.saveNotificationRules(this, json)
                        result.success(true)
                    }
                    "syncSchedules" -> {
                        val json = call.argument<String>("schedulesJson").orEmpty()
                        NativeAutomationStore.saveSchedules(this, json)
                        val loaded = NativeAutomationStore.loadSchedules(this)
                        ScheduleManager.syncAll(this, loaded)
                        result.success(true)
                    }
                    "pinScriptShortcut" -> {
                        val scriptId = call.argument<String>("scriptId").orEmpty()
                        val label = call.argument<String>("label").orEmpty().ifBlank { "PulseTap" }
                        if (scriptId.isBlank() || !ShortcutManagerCompat.isRequestPinShortcutSupported(this)) {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        val launchIntent = Intent(this, ShortcutLaunchActivity::class.java).apply {
                            action = ShortcutLaunchActivity.ACTION_RUN_SHORTCUT
                            putExtra(ShortcutLaunchActivity.EXTRA_SCRIPT_ID, scriptId)
                        }
                        val info = ShortcutInfoCompat.Builder(this, "pulsetap_$scriptId")
                            .setShortLabel(label.take(24))
                            .setIcon(IconCompat.createWithResource(this, R.mipmap.ic_launcher))
                            .setIntent(launchIntent)
                            .build()
                        val pinned = ShortcutManagerCompat.requestPinShortcut(this, info, null)
                        result.success(pinned)
                    }
                    "showOverlay" -> {
                        val service = PulseTapAccessibilityService.instance
                        if (service == null) {
                            result.error(
                                "ACCESSIBILITY_DISABLED",
                                "Enable PulseTap Accessibility Service first.",
                                null
                            )
                            return@setMethodCallHandler
                        }
                        val scriptJson = call.argument<String>("scriptJson")
                        if (scriptJson.isNullOrBlank()) {
                            result.error("INVALID_ARGS", "Missing scriptJson", null)
                            return@setMethodCallHandler
                        }
                        val script = NativeScript.fromJsonString(scriptJson)
                        service.showOverlay(script)
                        result.success(true)
                    }
                    "hideOverlay" -> {
                        PulseTapAccessibilityService.instance?.hideOverlay()
                        result.success(true)
                    }
                    "startExecution" -> {
                        PulseTapAccessibilityService.instance?.startExecution()
                        result.success(true)
                    }
                    "pauseExecution" -> {
                        PulseTapAccessibilityService.instance?.pauseExecution()
                        result.success(true)
                    }
                    "stopExecution" -> {
                        PulseTapAccessibilityService.instance?.stopExecution()
                        result.success(true)
                    }
                    "getCurrentScript" -> {
                        result.success(PulseTapAccessibilityService.instance?.getCurrentScriptJson())
                    }
                    "getServiceState" -> {
                        val svc = PulseTapAccessibilityService.instance
                        if (svc != null) {
                            result.success(svc.currentStateJson().toString())
                        } else {
                            result.success(null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, eventChannelName)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    ServiceEventBus.attachSink(events)
                }

                override fun onCancel(arguments: Any?) {
                    ServiceEventBus.attachSink(null)
                }
            })
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == screenCaptureRequestCode) {
            val callback = pendingCaptureResult
            pendingCaptureResult = null
            if (resultCode == Activity.RESULT_OK && data != null) {
                val svcIntent = Intent(this, ScreenCaptureService::class.java).apply {
                    putExtra(ScreenCaptureService.EXTRA_RESULT_CODE, resultCode)
                    putExtra(ScreenCaptureService.EXTRA_RESULT_DATA, data)
                }
                ContextCompat.startForegroundService(this, svcIntent)
                callback?.success(true)
            } else {
                callback?.success(false)
            }
        }
    }

    private fun isNotificationListenerEnabled(): Boolean {
        if (PulseTapNotificationListenerService.isConnected) return true
        val flat = Settings.Secure.getString(contentResolver, "enabled_notification_listeners").orEmpty()
        return flat.contains(packageName)
    }

    private fun buildPermissionMap(): Map<String, Boolean> {
        val accessibility = PulseTapAccessibilityService.instance != null
        val overlay = Settings.canDrawOverlays(this)
        val notifications = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            ContextCompat.checkSelfPermission(
                this,
                Manifest.permission.POST_NOTIFICATIONS
            ) == PackageManager.PERMISSION_GRANTED
        } else {
            true
        }
        val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
        val batteryIgnored = pm.isIgnoringBatteryOptimizations(packageName)

        return mapOf(
            "accessibility" to accessibility,
            "overlay" to overlay,
            "notifications" to notifications,
            "batteryOptimizationIgnored" to batteryIgnored,
            "notificationListener" to isNotificationListenerEnabled(),
            "exactAlarm" to ScheduleManager.canScheduleExactAlarms(this),
            "screenCaptureActive" to ScreenCaptureService.isRunning
        )
    }
}
