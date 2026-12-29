package online.prinako.pulsetap.app.schedule

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import online.prinako.pulsetap.app.models.NativeAutomationStore
import online.prinako.pulsetap.app.models.NativeSchedule
import java.util.Calendar

object ScheduleManager {
    const val EXTRA_SCHEDULE_ID = "schedule_id"
    const val EXTRA_SCRIPT_ID = "script_id"
    const val EXTRA_SCHEDULE_NAME = "schedule_name"
    const val EXTRA_AUTO_START = "auto_start"

    fun canScheduleExactAlarms(context: Context): Boolean {
        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            am.canScheduleExactAlarms()
        } else {
            true
        }
    }

    fun syncAll(context: Context, schedules: List<NativeSchedule>) {
        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        for (schedule in schedules) {
            cancelSchedule(context, am, schedule.id)
            if (schedule.enabled && schedule.scriptId.isNotBlank()) {
                armSchedule(context, am, schedule)
            }
        }
    }

    fun rescheduleAllFromStore(context: Context) {
        val schedules = NativeAutomationStore.loadSchedules(context)
        syncAll(context, schedules)
    }

    fun armSingleIfRepeating(context: Context, scheduleId: String) {
        val schedule = NativeAutomationStore.loadSchedules(context)
            .firstOrNull { it.id == scheduleId } ?: return
        if (!schedule.enabled || schedule.daysMask == 0) return
        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        armSchedule(context, am, schedule)
    }

    private fun armSchedule(context: Context, am: AlarmManager, schedule: NativeSchedule) {
        val triggerAt = computeNextTriggerMillis(schedule) ?: return
        val pi = buildPendingIntent(context, schedule)
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && !am.canScheduleExactAlarms()) {
                am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pi)
            } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pi)
            } else {
                am.setExact(AlarmManager.RTC_WAKEUP, triggerAt, pi)
            }
        } catch (_: SecurityException) {
            am.set(AlarmManager.RTC_WAKEUP, triggerAt, pi)
        }
    }

    private fun cancelSchedule(context: Context, am: AlarmManager, scheduleId: String) {
        val intent = Intent(context, ScheduledRunReceiver::class.java)
        val pi = PendingIntent.getBroadcast(
            context,
            scheduleId.hashCode(),
            intent,
            PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE
        )
        if (pi != null) {
            am.cancel(pi)
            pi.cancel()
        }
    }

    private fun buildPendingIntent(context: Context, schedule: NativeSchedule): PendingIntent {
        val intent = Intent(context, ScheduledRunReceiver::class.java).apply {
            putExtra(EXTRA_SCHEDULE_ID, schedule.id)
            putExtra(EXTRA_SCRIPT_ID, schedule.scriptId)
            putExtra(EXTRA_SCHEDULE_NAME, schedule.name)
            putExtra(EXTRA_AUTO_START, schedule.autoStart)
        }
        return PendingIntent.getBroadcast(
            context,
            schedule.id.hashCode(),
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    private fun computeNextTriggerMillis(schedule: NativeSchedule): Long? {
        val now = Calendar.getInstance()
        val candidate = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, schedule.hour)
            set(Calendar.MINUTE, schedule.minute)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }

        if (schedule.daysMask == 0) {
            if (!candidate.after(now)) {
                candidate.add(Calendar.DAY_OF_YEAR, 1)
            }
            return candidate.timeInMillis
        }

        for (dayOffset in 0..7) {
            val cal = (candidate.clone() as Calendar).apply {
                add(Calendar.DAY_OF_YEAR, dayOffset)
            }
            if (!cal.after(now)) continue
            // Calendar.SUNDAY == 1 -> bit 0
            val bit = 1 shl (cal.get(Calendar.DAY_OF_WEEK) - 1)
            if ((schedule.daysMask and bit) != 0) {
                return cal.timeInMillis
            }
        }
        return null
    }
}
