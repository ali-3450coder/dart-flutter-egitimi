package com.example.network_storage_lab

import android.security.NetworkSecurityPolicy
import android.util.AtomicFile
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.DataInputStream
import java.io.File
import java.io.FileNotFoundException
import java.io.IOException
import java.net.HttpURLConnection
import java.net.Proxy
import java.net.URL

class MainActivity : FlutterActivity() {
    private val note by lazy { AtomicFile(File(filesDir, "fixture.txt")) }
    private val endpoint = URL("http://10.0.2.2:18744/note")
    private val expected = "yerel-not-17"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "network_storage_lab")
        channel.setMethodCallHandler { call, result ->
            Thread {
                try {
                    when (call.method) {
                        "fetchAndSave" -> {
                            val payload = fetchFixture()
                            val stream = note.startWrite()
                            try {
                                stream.write(payload.toByteArray(Charsets.UTF_8))
                                note.finishWrite(stream)
                            } catch (error: IOException) {
                                note.failWrite(stream)
                                throw error
                            }
                            runOnUiThread { result.success(payload) }
                        }
                        "read" -> {
                            val payload = readNote()
                            runOnUiThread { result.success(payload) }
                        }
                        else -> runOnUiThread { result.notImplemented() }
                    }
                } catch (error: IOException) {
                    val denied = error.message.orEmpty().contains("cleartext", ignoreCase = true) &&
                        !NetworkSecurityPolicy.getInstance().isCleartextTrafficPermitted(endpoint.host)
                    val code = if (denied) "cleartext_blocked" else "io_error"
                    runOnUiThread { result.error(code, "Laboratuvar işlemi tamamlanamadı", null) }
                }
            }.start()
        }
    }

    private fun fetchFixture(): String {
        val connection = endpoint.openConnection(Proxy.NO_PROXY) as HttpURLConnection
        try {
            connection.connectTimeout = 3000
            connection.readTimeout = 3000
            connection.instanceFollowRedirects = false
            if (connection.responseCode != 200 || connection.contentLength != expected.length) {
                throw IOException("Beklenmeyen fixture yanıtı")
            }
            val bytes = ByteArray(expected.length)
            DataInputStream(connection.inputStream).use { it.readFully(bytes) }
            val value = bytes.toString(Charsets.UTF_8)
            if (value != expected) throw IOException("Beklenmeyen fixture içeriği")
            return value
        } finally {
            connection.disconnect()
        }
    }

    private fun readNote(): String? {
        return try {
            note.openRead().bufferedReader(Charsets.UTF_8).use { it.readText() }
        } catch (error: FileNotFoundException) {
            if (note.baseFile.exists()) throw error
            null
        }
    }
}
