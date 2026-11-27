package com.eliteAcademy.app

import android.app.Activity
import android.view.WindowManager
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * MethodChannel: elite_academy/screen_protection
 *
 * Registered on the FlutterEngine via [FlutterPlugin] so the handler stays
 * attached for the life of the engine (including after activity recreations).
 */
class ScreenProtectionPlugin : FlutterPlugin, MethodChannel.MethodCallHandler, ActivityAware {
    private var channel: MethodChannel? = null
    private var activity: Activity? = null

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

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
        applySecureFlag()
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
        applySecureFlag()
    }

    override fun onDetachedFromActivity() {
        activity = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "enableSecureFlag" -> {
                applySecureFlag()
                result.success(true)
            }
            "disableSecureFlag" -> {
                clearSecureFlag()
                result.success(true)
            }
            "isCaptureBlocked" -> result.success(!BuildConfig.ALLOW_SCREENSHOTS)
            "isScreenCaptured" -> result.success(false)
            "showPrivacyCover", "hidePrivacyCover" -> result.success(null)
            else -> result.notImplemented()
        }
    }

    private fun applySecureFlag() {
        if (BuildConfig.ALLOW_SCREENSHOTS) {
            clearSecureFlag()
            return
        }
        activity?.window?.setFlags(
            WindowManager.LayoutParams.FLAG_SECURE,
            WindowManager.LayoutParams.FLAG_SECURE,
        )
    }

    private fun clearSecureFlag() {
        activity?.window?.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
    }

    companion object {
        const val CHANNEL_NAME = "elite_academy/screen_protection"
    }
}
