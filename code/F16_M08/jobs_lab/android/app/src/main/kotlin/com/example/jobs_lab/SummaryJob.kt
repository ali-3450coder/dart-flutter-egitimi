package com.example.jobs_lab

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.job.JobParameters
import android.app.job.JobService
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.util.Log
import org.json.JSONObject

object JobState {
    const val channelId = "local_summaries"
    const val notificationId = 1608
    const val jobId = 1608
    const val numberKey = "number"

    @Volatile
    var activityVisible = false

    fun notifications(context: Context): NotificationManager =
        context.getSystemService(NotificationManager::class.java)

    fun installChannel(context: Context) {
        if (Build.VERSION.SDK_INT >= 26) {
            notifications(context).createNotificationChannel(
                NotificationChannel(channelId, "Yerel özetler", NotificationManager.IMPORTANCE_DEFAULT)
            )
        }
    }

    fun canNotify(context: Context): Boolean {
        if (Build.VERSION.SDK_INT >= 33 &&
            context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) return false
        val manager = notifications(context)
        if (!manager.areNotificationsEnabled()) return false
        return Build.VERSION.SDK_INT < 26 ||
            (manager.getNotificationChannel(channelId)?.importance ?: NotificationManager.IMPORTANCE_NONE) != NotificationManager.IMPORTANCE_NONE
    }

    fun preferences(context: Context) =
        context.getSharedPreferences("local_jobs", Context.MODE_PRIVATE)

    fun trace(phase: String, vararg fields: Pair<String, Any>) {
        val data = JSONObject().put("phase", phase)
        for ((key, value) in fields) data.put(key, value)
        Log.i("F16_M08_NATIVE", data.toString())
    }
}

class SummaryJob : JobService() {
    override fun onStartJob(params: JobParameters): Boolean {
        val number = params.extras.getInt(JobState.numberKey)
        val background = !JobState.activityVisible
        JobState.installChannel(this)
        val posted = postSummary(number)
        JobState.preferences(this).edit()
            .putInt("completed", number)
            .putBoolean("posted", posted)
            .putBoolean("background", background)
            .apply()
        JobState.trace("job", "number" to number, "background" to background, "posted" to posted)
        return false
    }

    private fun postSummary(number: Int): Boolean {
        if (!JobState.canNotify(this)) return false
        val action = PendingIntent.getActivity(
            this, 0, Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )
        @Suppress("DEPRECATION")
        val builder = if (Build.VERSION.SDK_INT >= 26) Notification.Builder(this, JobState.channelId)
                      else Notification.Builder(this)
        val notification = builder
            .setSmallIcon(android.R.drawable.ic_dialog_info)
            .setContentTitle("Yerel özet hazır")
            .setContentText("Görev $number tamamlandı")
            .setContentIntent(action)
            .setAutoCancel(true)
            .build()
        return try {
            JobState.notifications(this).notify(JobState.notificationId, notification)
            true
        } catch (_: SecurityException) {
            false
        }
    }

    override fun onStopJob(params: JobParameters): Boolean = false
}
