package com.example.jobs_lab

import android.Manifest
import android.app.job.JobInfo
import android.app.job.JobScheduler
import android.content.ComponentName
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.os.PersistableBundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val permissionCode = 1608
    private var channel: MethodChannel? = null
    private var pendingPermission: MethodChannel.Result? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        JobState.installChannel(this)
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "egitim/f16_m08/jobs")
        channel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "requestNotifications" -> askPermission(result)
                "schedule" -> {
                    val number = (call.arguments as? Map<*, *>)?.get("number")
                    if (number !is Int || number !in 1..1000) {
                        result.error("BAD_NUMBER", "number 1 ile 1000 arasında olmalı", null)
                    } else {
                        result.success(schedule(number))
                    }
                }
                "snapshot" -> result.success(snapshot())
                else -> result.notImplemented()
            }
        }
    }

    private fun askPermission(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < 33 ||
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED
        ) {
            result.success(JobState.canNotify(this))
            return
        }
        if (pendingPermission != null) {
            result.error("BUSY", "İzin isteği zaten açık", null)
            return
        }
        pendingPermission = result
        requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), permissionCode)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int, permissions: Array<out String>, grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != permissionCode) return
        val result = pendingPermission
        pendingPermission = null
        result?.success(JobState.canNotify(this))
    }

    private fun schedule(number: Int): Boolean {
        val extras = PersistableBundle().apply { putInt(JobState.numberKey, number) }
        val job = JobInfo.Builder(JobState.jobId, ComponentName(this, SummaryJob::class.java))
            .setExtras(extras)
            .setMinimumLatency(2500)
            .setOverrideDeadline(12000)
            .build()
        val accepted = getSystemService(JobScheduler::class.java).schedule(job) == JobScheduler.RESULT_SUCCESS
        JobState.trace("schedule", "number" to number, "accepted" to accepted)
        return accepted
    }

    private fun snapshot(): Map<String, Any> {
        val saved = JobState.preferences(this)
        val active = JobState.notifications(this).activeNotifications.any { it.id == JobState.notificationId }
        return mapOf(
            "enabled" to JobState.canNotify(this),
            "completed" to saved.getInt("completed", 0),
            "posted" to saved.getBoolean("posted", false),
            "background" to saved.getBoolean("background", false),
            "active" to active
        )
    }

    override fun onStart() {
        super.onStart()
        JobState.activityVisible = true
        JobState.trace("activity_start")
    }

    override fun onStop() {
        JobState.activityVisible = false
        JobState.trace("activity_stop")
        super.onStop()
    }

    override fun onDestroy() {
        pendingPermission?.error("ACTIVITY_CLOSED", "İzin ekranı kapandı", null)
        pendingPermission = null
        channel?.setMethodCallHandler(null)
        channel = null
        super.onDestroy()
    }
}
