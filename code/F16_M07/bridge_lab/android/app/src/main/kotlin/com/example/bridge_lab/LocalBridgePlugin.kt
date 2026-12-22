package com.example.bridge_lab

import android.os.Handler
import android.os.Looper
import android.util.Log
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class LocalBridgePlugin :
    FlutterPlugin,
    MethodChannel.MethodCallHandler,
    EventChannel.StreamHandler {

    private var methods: MethodChannel? = null
    private var events: EventChannel? = null
    private val handler = Handler(Looper.getMainLooper())
    private var sink: EventChannel.EventSink? = null
    private var count = 0
    private var session = 0

    private val pulse = object : Runnable {
        override fun run() {
            val target = sink ?: return
            count += 1
            Log.i("F16_M07_NATIVE", "tick $session $count")
            target.success(count)
            handler.postDelayed(this, 250)
        }
    }

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        methods = MethodChannel(binding.binaryMessenger, "egitim/f16_m07/methods")
        methods?.setMethodCallHandler(this)
        events = EventChannel(binding.binaryMessenger, "egitim/f16_m07/events")
        events?.setStreamHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "double") {
            result.notImplemented()
            return
        }
        val value = (call.arguments as? Map<*, *>)?.get("value")
        if (value !is Int || value !in 0..1000) {
            result.error("BAD_VALUE", "value 0 ile 1000 arasında Int olmalı", null)
            return
        }
        result.success(value * 2)
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        stopPulses()
        session += 1
        count = 0
        sink = events
        Log.i("F16_M07_NATIVE", "listen $session")
        handler.postDelayed(pulse, 250)
    }

    override fun onCancel(arguments: Any?) {
        stopPulses()
    }

    private fun stopPulses() {
        handler.removeCallbacks(pulse)
        if (sink != null) Log.i("F16_M07_NATIVE", "cancel $session")
        sink = null
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        stopPulses()
        methods?.setMethodCallHandler(null)
        events?.setStreamHandler(null)
        methods = null
        events = null
    }
}
