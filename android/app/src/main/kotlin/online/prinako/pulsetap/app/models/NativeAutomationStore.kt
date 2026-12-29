package online.prinako.pulsetap.app.models

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject

data class NativeNotificationRule(
    val id: String,
    val name: String,
    val enabled: Boolean,
    val packageFilter: String,
    val titleContains: String,
    val textContains: String,
    val scriptId: String,
    val cooldownMs: Long
) {
    companion object {
        fun fromJson(obj: JSONObject): NativeNotificationRule = NativeNotificationRule(
            id = obj.optString("id", ""),
            name = obj.optString("name", ""),
            enabled = obj.optBoolean("enabled", true),
            packageFilter = obj.optString("packageFilter", ""),
            titleContains = obj.optString("titleContains", ""),
            textContains = obj.optString("textContains", ""),
            scriptId = obj.optString("scriptId", ""),
            cooldownMs = obj.optLong("cooldownMs", 5000L).coerceAtLeast(500L)
        )
    }
}

data class NativeSchedule(
    val id: String,
    val name: String,
    val enabled: Boolean,
    val scriptId: String,
    val hour: Int,
    val minute: Int,
    val daysMask: Int, // bit 0 = Sun .. bit 6 = Sat; 0 = one-shot next occurrence
    val autoStart: Boolean
) {
    companion object {
        fun fromJson(obj: JSONObject): NativeSchedule = NativeSchedule(
            id = obj.optString("id", ""),
            name = obj.optString("name", ""),
            enabled = obj.optBoolean("enabled", true),
            scriptId = obj.optString("scriptId", ""),
            hour = obj.optInt("hour", 9).coerceIn(0, 23),
            minute = obj.optInt("minute", 0).coerceIn(0, 59),
            daysMask = obj.optInt("daysMask", 0),
            autoStart = obj.optBoolean("autoStart", true)
        )
    }
}

object NativeAutomationStore {
    private const val PREFS = "pulsetap_native_automation"
    private const val KEY_SCRIPTS = "scripts_map_json"
    private const val KEY_RULES = "notification_rules_json"
    private const val KEY_SCHEDULES = "schedules_json"

    fun saveScriptsMap(context: Context, scriptsJsonArray: String) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        prefs.edit().putString(KEY_SCRIPTS, scriptsJsonArray).apply()
    }

    fun findScriptById(context: Context, scriptId: String): NativeScript? {
        val raw = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY_SCRIPTS, null) ?: return null
        return try {
            val arr = JSONArray(raw)
            for (i in 0 until arr.length()) {
                val obj = arr.getJSONObject(i)
                if (obj.optString("id") == scriptId) {
                    return NativeScript.fromJsonString(obj.toString())
                }
            }
            null
        } catch (_: Exception) {
            null
        }
    }

    fun saveNotificationRules(context: Context, rulesJsonArray: String) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY_RULES, rulesJsonArray)
            .apply()
    }

    fun loadNotificationRules(context: Context): List<NativeNotificationRule> {
        val raw = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY_RULES, null) ?: return emptyList()
        return try {
            val arr = JSONArray(raw)
            List(arr.length()) { i -> NativeNotificationRule.fromJson(arr.getJSONObject(i)) }
        } catch (_: Exception) {
            emptyList()
        }
    }

    fun saveSchedules(context: Context, schedulesJsonArray: String) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY_SCHEDULES, schedulesJsonArray)
            .apply()
    }

    fun loadSchedules(context: Context): List<NativeSchedule> {
        val raw = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY_SCHEDULES, null) ?: return emptyList()
        return try {
            val arr = JSONArray(raw)
            List(arr.length()) { i -> NativeSchedule.fromJson(arr.getJSONObject(i)) }
        } catch (_: Exception) {
            emptyList()
        }
    }
}
