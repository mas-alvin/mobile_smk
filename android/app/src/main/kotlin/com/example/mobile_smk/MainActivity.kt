package com.example.mobile_smk

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel

class MainActivity : FlutterActivity() {
    private val compassChannel = "mobile_smk/compass"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, compassChannel)
            .setStreamHandler(object : EventChannel.StreamHandler, SensorEventListener {
                private var sensorManager: SensorManager? = null
                private var eventSink: EventChannel.EventSink? = null
                private val gravity = FloatArray(3)
                private val geomagnetic = FloatArray(3)
                private var hasGravity = false
                private var hasGeomagnetic = false

                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    eventSink = events
                    val sm = getSystemService(Context.SENSOR_SERVICE) as? SensorManager
                    sensorManager = sm
                    if (sm == null) {
                        events?.error("NO_SENSOR", "SensorManager unavailable", null)
                        return
                    }

                    val rotSensor = sm.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR)
                    if (rotSensor != null) {
                        sm.registerListener(this, rotSensor, SensorManager.SENSOR_DELAY_UI)
                    } else {
                        val accel = sm.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)
                        val mag = sm.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD)
                        if (accel != null && mag != null) {
                            sm.registerListener(this, accel, SensorManager.SENSOR_DELAY_UI)
                            sm.registerListener(this, mag, SensorManager.SENSOR_DELAY_UI)
                        } else {
                            events?.error("NO_MAGNETOMETER", "Compass sensor not present", null)
                        }
                    }
                }

                override fun onCancel(arguments: Any?) {
                    sensorManager?.unregisterListener(this)
                    eventSink = null
                }

                override fun onSensorChanged(event: SensorEvent?) {
                    val sink = eventSink ?: return
                    if (event == null) return

                    if (event.sensor.type == Sensor.TYPE_ROTATION_VECTOR) {
                        val rotMatrix = FloatArray(9)
                        val orientation = FloatArray(3)
                        SensorManager.getRotationMatrixFromVector(rotMatrix, event.values)
                        SensorManager.getOrientation(rotMatrix, orientation)
                        val azimuth = ((Math.toDegrees(orientation[0].toDouble()) + 360.0) % 360.0)
                        sink.success(azimuth)
                        return
                    }

                    if (event.sensor.type == Sensor.TYPE_ACCELEROMETER) {
                        System.arraycopy(event.values, 0, gravity, 0, 3)
                        hasGravity = true
                    } else if (event.sensor.type == Sensor.TYPE_MAGNETIC_FIELD) {
                        System.arraycopy(event.values, 0, geomagnetic, 0, 3)
                        hasGeomagnetic = true
                    }

                    if (hasGravity && hasGeomagnetic) {
                        val r = FloatArray(9)
                        val i = FloatArray(9)
                        if (SensorManager.getRotationMatrix(r, i, gravity, geomagnetic)) {
                            val orientation = FloatArray(3)
                            SensorManager.getOrientation(r, orientation)
                            val azimuth = ((Math.toDegrees(orientation[0].toDouble()) + 360.0) % 360.0)
                            sink.success(azimuth)
                        }
                    }
                }

                override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {
                    // No-op
                }
            })
    }
}
