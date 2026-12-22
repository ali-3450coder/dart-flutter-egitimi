package com.example.permission_lab

import android.Manifest
import android.app.NotificationManager
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val permission = Manifest.permission.POST_NOTIFICATIONS
    private val requestCode = 17
    private val history by lazy { getSharedPreferences("permission_lab", MODE_PRIVATE) }
    private var pendingRequest: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "permission_lab").setMethodCallHandler { call, result ->
            when (call.method) {
                "status" -> result.success(permissionStatus())
                "request" -> requestNotificationPermission(result)
                "settings" -> {
                    val intent = Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                        .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                    try {
                        startActivity(intent)
                        result.success(null)
                    } catch (error: android.content.ActivityNotFoundException) {
                        result.error("SETTINGS_UNAVAILABLE", "Bildirim ayarları açılamadı.", null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun permissionStatus(): String {
        val enabled = getSystemService(NotificationManager::class.java).areNotificationsEnabled()
        if (Build.VERSION.SDK_INT < 33) return if (enabled) "allowed" else "settings"
        if (checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED) {
            history.edit().remove("rationale_seen").apply()
            return if (enabled) "allowed" else "settings"
        }
        if (shouldShowRequestPermissionRationale(permission)) {
            history.edit().putBoolean("rationale_seen", true).apply()
            return "rationale"
        }
        return if (history.getBoolean("rationale_seen", false)) "settings" else "ask"
    }

    private fun requestNotificationPermission(result: MethodChannel.Result) {
        if (pendingRequest != null) {
            result.error("REQUEST_IN_PROGRESS", "Bir izin isteği zaten açık.", null)
            return
        }
        val status = permissionStatus()
        if (status != "ask" && status != "rationale") {
            result.success(status)
            return
        }
        pendingRequest = result
        requestPermissions(arrayOf(permission), requestCode)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != this.requestCode) return
        val result = pendingRequest
        pendingRequest = null
        result?.success(permissionStatus())
    }
}
