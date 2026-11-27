package com.eliteAcademy.app

import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

/**
 * Registers security plugins on the same [FlutterEngine] used by Flutter.
 * FLAG_SECURE is also applied early in the Activity lifecycle so capture
 * protection is active even before Dart invokes enableSecureFlag.
 */
class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        applySecureFlag()
    }

    override fun onResume() {
        super.onResume()
        applySecureFlag()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Use FlutterPlugin registration so channels stay bound to this engine.
        flutterEngine.plugins.add(ScreenProtectionPlugin())
        flutterEngine.plugins.add(DeviceSecurityPlugin())
    }

    private fun applySecureFlag() {
        if (BuildConfig.ALLOW_SCREENSHOTS) {
            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
            return
        }
        window.setFlags(
            WindowManager.LayoutParams.FLAG_SECURE,
            WindowManager.LayoutParams.FLAG_SECURE,
        )
    }
}
