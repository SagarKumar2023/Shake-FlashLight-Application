package com.example.shake_torch

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraManager
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat
import kotlin.math.sqrt

class ShakeTorchService : Service(), SensorEventListener {

    private lateinit var sensorManager: SensorManager
    private var accelerometer: Sensor? = null

    private lateinit var cameraManager: CameraManager
    private var cameraId: String? = null

    private var isTorchOn = false
    private var lastShakeTime = 0L

    // 🔥 UPDATED (dynamic threshold)
    private var shakeThreshold = 13.5f
    private val shakeCooldown = 900L

    override fun onCreate() {
        super.onCreate()

        startAsForegroundService()

        sensorManager = getSystemService(Context.SENSOR_SERVICE) as SensorManager
        accelerometer = sensorManager.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)

        cameraManager = getSystemService(Context.CAMERA_SERVICE) as CameraManager
        cameraId = getBackCameraWithFlash()

        accelerometer?.let {
            sensorManager.registerListener(
                this,
                it,
                SensorManager.SENSOR_DELAY_UI
            )
        }
    }

    // 🔥 INTENSITY RECEIVE
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {

        if (intent?.action == "UPDATE_INTENSITY") {
            val intensity = intent.getDoubleExtra("intensity", 0.5)
            shakeThreshold = mapIntensityToThreshold(intensity).toFloat()
        }

        return START_STICKY
    }

    // 🔥 MAPPING FUNCTION
    private fun mapIntensityToThreshold(intensity: Double): Double {
        val minThreshold = 10.5
        val maxThreshold = 18.0
        return maxThreshold - ((maxThreshold - minThreshold) * intensity)
    }

    private fun startAsForegroundService() {
        val channelId = "shake_torch_service"

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                channelId,
                "Shake Torch Service",
                NotificationManager.IMPORTANCE_LOW
            )

            val manager = getSystemService(NotificationManager::class.java)
            manager.createNotificationChannel(channel)
        }

        val notification = NotificationCompat.Builder(this, channelId)
            .setContentTitle("Shake Torch Active")
            .setContentText("Shake your phone to toggle torch")
            .setSmallIcon(android.R.drawable.ic_menu_camera)
            .setOngoing(true)
            .build()

        startForeground(101, notification)
    }

    private fun getBackCameraWithFlash(): String? {
        for (id in cameraManager.cameraIdList) {
            val characteristics = cameraManager.getCameraCharacteristics(id)
            val hasFlash = characteristics.get(
                CameraCharacteristics.FLASH_INFO_AVAILABLE
            ) == true

            val facing = characteristics.get(
                CameraCharacteristics.LENS_FACING
            )

            if (hasFlash && facing == CameraCharacteristics.LENS_FACING_BACK) {
                return id
            }
        }
        return null
    }

    override fun onSensorChanged(event: SensorEvent?) {
        event ?: return

        val x = event.values[0]
        val y = event.values[1]
        val z = event.values[2]

        val acceleration = sqrt((x * x + y * y + z * z).toDouble()).toFloat()

        val currentTime = System.currentTimeMillis()

        if (
            acceleration > shakeThreshold &&
            currentTime - lastShakeTime > shakeCooldown
        ) {
            lastShakeTime = currentTime
            toggleTorch()
        }
    }

    private fun toggleTorch() {
        val id = cameraId ?: return

        try {
            isTorchOn = !isTorchOn
            cameraManager.setTorchMode(id, isTorchOn)
        } catch (e: Exception) {
            isTorchOn = false
            e.printStackTrace()
        }
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}

    override fun onDestroy() {
        sensorManager.unregisterListener(this)

        try {
            cameraId?.let {
                cameraManager.setTorchMode(it, false)
            }
        } catch (_: Exception) {}

        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null
}