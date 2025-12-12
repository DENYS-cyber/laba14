package com.example.lab14  // <- заміни на свій package name якщо інший

import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.text.SimpleDateFormat
import java.util.*

class MainActivity: FlutterActivity() {
    private val CHANNEL = "lab14/native_time"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "getCurrentTime") {
                try {
                    val sdf = SimpleDateFormat("HH:mm:ss", Locale.getDefault())
                    val currentTime = sdf.format(Date())
                    result.success(currentTime)
                } catch (e: Exception) {
                    result.error("ERR_TIME", e.message, null)
                }
            } else {
                result.notImplemented()
            }
        }
    }
}
