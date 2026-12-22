package com.example.gradle_lab

import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "egitim/f17_m01/build")
        channel?.setMethodCallHandler { call, result ->
            if (call.method == "read") {
                result.success(
                    mapOf(
                        "applicationId" to packageName,
                        "namespace" to MainActivity::class.java.packageName,
                        "targetSdk" to applicationInfo.targetSdkVersion,
                        "runtimeSdk" to Build.VERSION.SDK_INT
                    )
                )
            } else {
                result.notImplemented()
            }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        channel?.setMethodCallHandler(null)
        channel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
