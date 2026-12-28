package com.pulsetap.app

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import com.pulsetap.app.models.NativeScript
import com.pulsetap.app.service.PulseTapAccessibilityService
import com.pulsetap.app.service.ServiceEventBus
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val controlChannelName = "com.pulsetap.app/control"
    private val eventChannelName = "com.pulsetap.app/events"
    private val notificationRequestCode = 1001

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
            "batteryOptimizationIgnored" to batteryIgnored
        )
    }
}
