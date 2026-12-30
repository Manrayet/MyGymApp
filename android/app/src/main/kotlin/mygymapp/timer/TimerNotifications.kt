package mygymapp.timer

import android.Manifest
import android.app.Activity
import android.app.AlarmManager
import android.app.Application
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.media.RingtoneManager
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.text.DateFormat
import java.util.Date
import java.util.Locale

private const val LIVE_CHANNEL = "timer_live"
private const val COUNTDOWN_ID = 1
private const val DONE_ID = 2
private const val WATCH_ID = 3
private const val ACTION_BUTTON = "mygymapp.timer.ACTION"
private const val ACTION_ALARM = "mygymapp.timer.ALARM"
private const val FLAGS = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE

/** Link with the Flutter side. Call [attach] from MainActivity. */
object TimerBridge {
    private var channel: MethodChannel? = null

    @Volatile
    var visible = false

    fun attach(activity: Activity, engine: FlutterEngine) {
        val method = MethodChannel(engine.dartExecutor.binaryMessenger, "mygymapp/timer")
        channel = method
        method.setMethodCallHandler { call, result ->
            when (call.method) {
                "sync" -> {
                    TimerNotifications.sync(
                        activity.applicationContext,
                        call.argument<String>("part") ?: "all",
                    )
                    result.success(null)
                }
                "requestPermission" -> {
                    if (Build.VERSION.SDK_INT >= 33 &&
                        activity.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
                        PackageManager.PERMISSION_GRANTED
                    ) {
                        activity.requestPermissions(
                            arrayOf(Manifest.permission.POST_NOTIFICATIONS), 71,
                        )
                    }
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
        activity.application.registerActivityLifecycleCallbacks(
            object : Application.ActivityLifecycleCallbacks {
                override fun onActivityResumed(a: Activity) {
                    if (a === activity) visible = true
                }

                override fun onActivityPaused(a: Activity) {
                    if (a === activity) visible = false
                }

                override fun onActivityCreated(a: Activity, b: Bundle?) {}
                override fun onActivityStarted(a: Activity) {}
                override fun onActivityStopped(a: Activity) {}
                override fun onActivitySaveInstanceState(a: Activity, b: Bundle) {}
                override fun onActivityDestroyed(a: Activity) {}
            },
        )
    }

    fun changed() {
        Handler(Looper.getMainLooper()).post { channel?.invokeMethod("changed", null) }
    }
}

/** Buttons and end-of-countdown alarm; works with the app closed. */
class TimerReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            ACTION_ALARM -> TimerNotifications.finished(context)
            ACTION_BUTTON -> {
                val button = intent.getStringExtra("button") ?: return
                TimerNotifications.apply(context, button)
                TimerBridge.changed()
            }
        }
    }
}

object TimerNotifications {
    // Same folder Flutter's getApplicationDocumentsDirectory() returns.
    private fun file(c: Context) =
        File(c.getDir("flutter", Context.MODE_PRIVATE), "timer_session.json")

    private fun read(c: Context): JSONObject? =
        try {
            JSONObject(file(c).readText())
        } catch (e: Exception) {
            null
        }

    private fun write(c: Context, s: JSONObject) = file(c).writeText(s.toString())

    private fun label(s: JSONObject, key: String): String =
        s.optJSONObject("labels")?.optString(key, key) ?: key

    private fun res(c: Context, type: String, name: String): Int =
        c.resources.getIdentifier(name, type, c.packageName)

    fun sync(c: Context, part: String) {
        val s = read(c) ?: return
        if (part != "stopwatch") countdown(c, s)
        if (part != "countdown") stopwatch(c, s)
    }

    /** Applies a notification button to the session. */
    fun apply(c: Context, button: String) {
        val s = read(c) ?: return
        val now = System.currentTimeMillis()
        val countdown = s.optString("countdown")
        val watch = s.optString("watch")

        when (button) {
            "countdown_pause" -> if (countdown == "running") {
                s.put("remainingMs", maxOf(0L, s.getLong("endsAtMs") - now))
                s.put("countdown", "paused")
            }
            "countdown_resume" -> if (countdown == "paused") {
                s.put("endsAtMs", now + s.getLong("remainingMs"))
                s.put("countdown", "running")
            }
            "countdown_stop" -> s.put("countdown", "idle")
            "watch_lap" -> if (watch == "running") {
                s.getJSONArray("laps").put(now - s.getLong("startedAtMs"))
            }
            "watch_pause" -> if (watch == "running") {
                s.put("elapsedMs", now - s.getLong("startedAtMs"))
                s.put("watch", "paused")
            }
            "watch_resume" -> if (watch == "paused") {
                s.put("startedAtMs", now - s.getLong("elapsedMs"))
                s.put("watch", "running")
            }
            "watch_stop" -> {
                s.put("watch", "idle")
                s.put("elapsedMs", 0)
                s.put("laps", JSONArray())
            }
        }
        write(c, s)
        sync(c, if (button.startsWith("countdown")) "countdown" else "stopwatch")
    }

    private fun countdown(c: Context, s: JSONObject) {
        val manager = NotificationManagerCompat.from(c)
        val total = s.optInt("durationSeconds")
        val target = "${total / 60} m ${total % 60} s"

        when (s.optString("countdown")) {
            "running" -> {
                val endsAt = s.getLong("endsAtMs")
                val left = endsAt - System.currentTimeMillis()
                if (left <= 0) {
                    manager.cancel(COUNTDOWN_ID)
                    return
                }
                val end = DateFormat.getTimeInstance(DateFormat.SHORT).format(Date(endsAt))
                post(
                    c, s, COUNTDOWN_ID, "ic_notif_timer",
                    title = label(s, "timer"),
                    subtitle = "$target / $end",
                    base = SystemClock.elapsedRealtime() + left,
                    countDown = true,
                    frozen = null,
                    buttons = listOf("countdown_stop" to "cancel", "countdown_pause" to "pause"),
                    timeout = left,
                )
                schedule(c, endsAt)
            }
            "paused" -> {
                cancelAlarm(c)
                manager.cancel(DONE_ID)
                val left = (s.getLong("remainingMs") + 999) / 1000
                post(
                    c, s, COUNTDOWN_ID, "ic_notif_timer",
                    title = label(s, "timer"),
                    subtitle = "$target · ${label(s, "paused")}",
                    base = 0,
                    countDown = true,
                    frozen = String.format(Locale.US, "%02d:%02d", left / 60, left % 60),
                    buttons = listOf("countdown_stop" to "cancel", "countdown_resume" to "resume"),
                    timeout = null,
                )
            }
            else -> {
                cancelAlarm(c)
                manager.cancel(COUNTDOWN_ID)
                manager.cancel(DONE_ID)
            }
        }
    }

    private fun stopwatch(c: Context, s: JSONObject) {
        val state = s.optString("watch")
        if (state != "running" && state != "paused") {
            NotificationManagerCompat.from(c).cancel(WATCH_ID)
            return
        }
        val running = state == "running"
        val laps = s.optJSONArray("laps")?.length() ?: 0
        val lapText =
            if (laps == 0) label(s, "noLaps")
            else label(s, "laps").replace("{n}", laps.toString())

        val base =
            if (running) {
                SystemClock.elapsedRealtime() -
                    (System.currentTimeMillis() - s.getLong("startedAtMs"))
            } else {
                0L
            }
        val ms = s.optLong("elapsedMs")
        val frozen =
            if (running) null
            else String.format(
                Locale.US, "%02d:%02d.%02d",
                ms / 60000, (ms / 1000) % 60, (ms / 10) % 100,
            )

        post(
            c, s, WATCH_ID, "ic_notif_stopwatch",
            title = label(s, "stopwatch"),
            subtitle = if (running) lapText else "${label(s, "paused")} · $lapText",
            base = base,
            countDown = false,
            frozen = frozen,
            buttons =
                if (running) listOf("watch_lap" to "lap", "watch_pause" to "stop")
                else listOf("watch_stop" to "reset", "watch_resume" to "resume"),
            timeout = null,
        )
    }

    private fun views(
        c: Context,
        layout: String,
        icon: String,
        subtitle: String,
        base: Long,
        countDown: Boolean,
        frozen: String?,
    ): RemoteViews {
        val view = RemoteViews(c.packageName, res(c, "layout", layout))
        val chronometer = res(c, "id", "timer_chrono")
        val still = res(c, "id", "timer_frozen")
        view.setImageViewResource(res(c, "id", "timer_icon"), res(c, "drawable", icon))
        view.setTextViewText(res(c, "id", "timer_subtitle"), subtitle)

        // A stopped Chronometer drifts when redrawn, so paused uses plain text.
        view.setViewVisibility(chronometer, if (frozen == null) View.VISIBLE else View.GONE)
        view.setViewVisibility(still, if (frozen == null) View.GONE else View.VISIBLE)
        if (frozen == null) {
            view.setChronometer(chronometer, base, null, true)
            view.setChronometerCountDown(chronometer, countDown)
        } else {
            view.setTextViewText(still, frozen)
        }
        return view
    }

    private fun openApp(c: Context): PendingIntent =
        PendingIntent.getActivity(
            c, 0, c.packageManager.getLaunchIntentForPackage(c.packageName)!!, FLAGS,
        )

    private fun button(c: Context, name: String): PendingIntent =
        PendingIntent.getBroadcast(
            c,
            name.hashCode(),
            Intent(c, TimerReceiver::class.java).setAction(ACTION_BUTTON).putExtra("button", name),
            FLAGS,
        )

    private fun post(
        c: Context,
        s: JSONObject,
        id: Int,
        icon: String,
        title: String,
        subtitle: String,
        base: Long,
        countDown: Boolean,
        frozen: String?,
        buttons: List<Pair<String, String>>,
        timeout: Long?,
    ) {
        createLiveChannel(c, label(s, "timer"))
        val small =
            views(c, "timer_notification_small", icon, subtitle, base, countDown, frozen)
        val big = views(c, "timer_notification_big", icon, subtitle, base, countDown, frozen)

        val builder = NotificationCompat.Builder(c, LIVE_CHANNEL)
            .setSmallIcon(res(c, "drawable", "ic_stat_timer"))
            // Used by watches and by launchers that ignore custom layouts.
            .setContentTitle(title)
            .setContentText(subtitle)
            .setStyle(NotificationCompat.DecoratedCustomViewStyle())
            .setCustomContentView(small)
            .setCustomBigContentView(big)
            .setContentIntent(openApp(c))
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            .setCategory(NotificationCompat.CATEGORY_STOPWATCH)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setPriority(NotificationCompat.PRIORITY_DEFAULT)

        for ((name, key) in buttons) {
            builder.addAction(0, label(s, key), button(c, name))
        }
        if (timeout != null) builder.setTimeoutAfter(timeout)
        notify(c, id, builder.build())
    }

    private fun notify(c: Context, id: Int, notification: Notification) {
        try {
            NotificationManagerCompat.from(c).notify(id, notification)
        } catch (e: SecurityException) {
            // Notification permission refused.
        }
    }

    private fun createLiveChannel(c: Context, name: String) {
        if (Build.VERSION.SDK_INT < 26) return
        // Default importance (not "silent") so it shows on the lock screen,
        // with sound and vibration removed.
        val channel =
            NotificationChannel(LIVE_CHANNEL, name, NotificationManager.IMPORTANCE_DEFAULT)
        channel.setSound(null, null)
        channel.enableVibration(false)
        channel.setShowBadge(false)
        channel.lockscreenVisibility = Notification.VISIBILITY_PUBLIC
        c.getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
    }

    private fun alarm(c: Context): PendingIntent =
        PendingIntent.getBroadcast(
            c, 100, Intent(c, TimerReceiver::class.java).setAction(ACTION_ALARM), FLAGS,
        )

    private fun schedule(c: Context, at: Long) {
        val manager = c.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        if (Build.VERSION.SDK_INT < 31 || manager.canScheduleExactAlarms()) {
            manager.setAlarmClock(AlarmManager.AlarmClockInfo(at, openApp(c)), alarm(c))
        } else {
            manager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, alarm(c))
        }
    }

    private fun cancelAlarm(c: Context) {
        (c.getSystemService(Context.ALARM_SERVICE) as AlarmManager).cancel(alarm(c))
    }

    fun finished(c: Context) {
        // With the app on screen, Flutter signals the end itself.
        if (TimerBridge.visible) return
        val s = read(c) ?: return
        if (s.optString("countdown") != "running") return
        s.put("countdown", "idle")
        write(c, s)
        NotificationManagerCompat.from(c).cancel(COUNTDOWN_ID)

        val timings = s.optJSONArray("vibration") ?: JSONArray()
        val pattern = LongArray(timings.length()) { timings.getLong(it) }
        // A channel's vibration cannot change: one channel per pattern.
        val id = "timer_end_" + if (pattern.isEmpty()) "silent" else pattern.joinToString("_")

        if (Build.VERSION.SDK_INT >= 26) {
            val channel =
                NotificationChannel(id, label(s, "done"), NotificationManager.IMPORTANCE_HIGH)
            channel.lockscreenVisibility = Notification.VISIBILITY_PUBLIC
            channel.enableVibration(pattern.isNotEmpty())
            if (pattern.isNotEmpty()) channel.vibrationPattern = pattern
            channel.setSound(
                RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION),
                AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM).build(),
            )
            c.getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
        }

        val builder = NotificationCompat.Builder(c, id)
            .setSmallIcon(res(c, "drawable", "ic_stat_timer"))
            .setContentTitle(label(s, "done"))
            .setContentText(label(s, "timer"))
            .setContentIntent(openApp(c))
            .setAutoCancel(true)
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
        if (pattern.isNotEmpty()) builder.setVibrate(pattern)
        notify(c, DONE_ID, builder.build())
        TimerBridge.changed()
    }
}
