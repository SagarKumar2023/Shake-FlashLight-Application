package com.example.shake_torch

import android.content.Intent
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val channelName = "shake_torch_channel"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            channelName
        ).setMethodCallHandler { call, result ->

            when (call.method) {

                "startShakeService" -> {
                    val intent = Intent(this, ShakeTorchService::class.java)

                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        startForegroundService(intent)
                    } else {
                        startService(intent)
                    }

                    result.success(true)
                }

                "stopShakeService" -> {
                    stopService(Intent(this, ShakeTorchService::class.java))
                    result.success(true)
                }

                "updateShakeIntensity" -> {
                    val intensity = call.argument<Double>("intensity") ?: 0.5

                    val intent = Intent(this, ShakeTorchService::class.java)
                    intent.action = "UPDATE_INTENSITY"
                    intent.putExtra("intensity", intensity)

                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        startForegroundService(intent)
                    } else {
                        startService(intent)
                    }

                    result.success(true)
                }

                else -> result.notImplemented()
            }
        }
    }
}