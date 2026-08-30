package com.example.elite_academy

import android.os.Build
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * MethodChannel: elite_academy/device_security
 *
 * Multi-signal Android emulator detection for Flutter.
 */
class DeviceSecurityPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private var channel: MethodChannel? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(
            binding.binaryMessenger,
            CHANNEL_NAME,
        ).also { it.setMethodCallHandler(this) }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "checkVirtualDevice" -> {
                val emulator = EmulatorDetector.isEmulator()
                result.success(
                    mapOf(
                        "isEmulator" to emulator,
                        "isSimulator" to false,
                        "isVirtualDevice" to emulator,
                        "platform" to "android",
                    ),
                )
            }
            "isEmulator" -> result.success(EmulatorDetector.isEmulator())
            "isSimulator" -> result.success(false)
            "isVirtualDevice" -> result.success(EmulatorDetector.isEmulator())
            else -> result.notImplemented()
        }
    }

    companion object {
        const val CHANNEL_NAME = "elite_academy/device_security"
    }
}

/**
 * Multi-signal emulator detection.
 *
 * High-confidence singles (goldfish/ranchu/Genymotion/sdk_gphone) block alone.
 * Weaker heuristic matches require a score threshold so real OEM devices
 * (tablets/phones with unusual Build strings) are not false-positived.
 */
internal object EmulatorDetector {
    fun isEmulator(): Boolean {
        val fingerprint = Build.FINGERPRINT.orEmpty().lowercase()
        val model = Build.MODEL.orEmpty().lowercase()
        val manufacturer = Build.MANUFACTURER.orEmpty().lowercase()
        val brand = Build.BRAND.orEmpty().lowercase()
        val device = Build.DEVICE.orEmpty().lowercase()
        val product = Build.PRODUCT.orEmpty().lowercase()
        val hardware = Build.HARDWARE.orEmpty().lowercase()
        val board = Build.BOARD.orEmpty().lowercase()
        val host = Build.HOST.orEmpty().lowercase()

        if (manufacturer.contains("genymotion")) return true
        if (hardware.contains("goldfish") || hardware.contains("ranchu")) return true
        if (product.contains("sdk_gphone") || product.contains("sdk_google")) return true
        if (device.contains("generic_x86") || device.contains("generic_x86_64")) return true
        if (model.contains("emulator") || model.contains("android sdk built for")) return true
        if (fingerprint.contains("generic/sdk_gphone")) return true

        var score = 0

        if (fingerprint.startsWith("generic") ||
            fingerprint.startsWith("unknown") ||
            fingerprint.contains("emulator") ||
            fingerprint.contains("vbox") ||
            fingerprint.contains("test-keys")
        ) {
            score++
        }

        if (model.contains("google_sdk") ||
            model.contains("sdk") ||
            model.contains("droid4x") ||
            model == "virtualbox"
        ) {
            score++
        }

        if (manufacturer == "unknown" ||
            manufacturer.contains("genymotion") ||
            manufacturer.contains("bluestacks")
        ) {
            score++
        }

        if (brand.startsWith("generic") || brand == "generic") {
            score++
        }

        if (device.startsWith("generic") ||
            device.contains("goldfish") ||
            device.contains("ranchu") ||
            device.contains("vbox")
        ) {
            score++
        }

        if (product == "sdk" ||
            product == "google_sdk" ||
            product.contains("sdk") ||
            product.contains("emulator") ||
            product.contains("vbox") ||
            product.contains("genymotion")
        ) {
            score++
        }

        if (hardware.contains("vbox") ||
            hardware.contains("nox") ||
            board.contains("goldfish") ||
            board.contains("ranchu")
        ) {
            score++
        }

        if (host.contains("buildbot") || host.startsWith("android-build")) {
            score++
        }

        if (brand.startsWith("generic") && device.startsWith("generic")) {
            score += 2
        }

        return score >= 3
    }
}
