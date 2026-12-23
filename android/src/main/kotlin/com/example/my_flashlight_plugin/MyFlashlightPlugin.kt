package com.example.my_flashlight_plugin

import android.content.Context
import android.content.pm.PackageManager
import android.hardware.camera2.CameraAccessException
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraManager
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class MyFlashlightPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private lateinit var channel: MethodChannel
    private lateinit var context: Context
    private lateinit var cameraManager: CameraManager
    private var cameraId: String? = null
    private var isOn = false

    private val torchCallback = object : CameraManager.TorchCallback() {
        override fun onTorchModeChanged(id: String, enabled: Boolean) {
            if (id == cameraId) {
                isOn = enabled
            }
        }
    }

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        cameraManager = context.getSystemService(Context.CAMERA_SERVICE) as CameraManager
        cameraManager.registerTorchCallback(torchCallback, Handler(Looper.getMainLooper()))
        channel = MethodChannel(binding.binaryMessenger, "my_flashlight_plugin")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        cameraManager.unregisterTorchCallback(torchCallback)
        turnOff()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "toggle") {
            toggle(result)
        } else {
            result.notImplemented()
        }
    }

    private fun toggle(result: MethodChannel.Result) {
        try {
            val id = findCamera()
            if (id == null) {
                result.error("NO_FLASH", "На пристрої немає спалаху", null)
                return
            }
            cameraId = id
            cameraManager.setTorchMode(id, !isOn)
            isOn = !isOn
            result.success(isOn)
        } catch (e: CameraAccessException) {
            result.error("CAMERA_ERROR", "Камера зараз недоступна", null)
        } catch (e: IllegalArgumentException) {
            result.error("CAMERA_ERROR", "Не вдалося ввімкнути ліхтарик", null)
        }
    }

    private fun findCamera(): String? {
        if (!context.packageManager.hasSystemFeature(PackageManager.FEATURE_CAMERA_FLASH)) {
            return null
        }
        return cameraManager.cameraIdList.firstOrNull { id ->
            cameraManager.getCameraCharacteristics(id)
                .get(CameraCharacteristics.FLASH_INFO_AVAILABLE) == true
        }
    }

    private fun turnOff() {
        val id = cameraId
        if (id == null || !isOn) {
            return
        }
        try {
            cameraManager.setTorchMode(id, false)
        } catch (e: CameraAccessException) {
            isOn = false
        }
    }
}
