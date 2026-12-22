package com.example.release_lab

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        val channel = MethodChannel(
            messenger,
            "release_smoke_lab",
            StandardMethodCodec.INSTANCE,
            messenger.makeBackgroundTaskQueue(),
        )
        channel.setMethodCallHandler { call, result ->
            val settings = getSharedPreferences("release_smoke", MODE_PRIVATE)
            when (call.method) {
                "read" -> result.success(settings.getBoolean("checked", false))
                "save" -> result.success(settings.edit().putBoolean("checked", true).commit())
                else -> result.notImplemented()
            }
        }
    }
}
