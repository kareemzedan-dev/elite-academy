import 'package:flutter/foundation.dart';
import 'package:elite_academy/core/security/device_security_service.dart';
import 'package:elite_academy/core/security/screen_protection_service.dart';
import 'package:elite_academy/core/security/security_build_flags.dart';

/// Runs device + screen protection init after Splash has painted.
///
/// Safe to call multiple times; work is cached inside the services.
class AppStartupSecurity {
  AppStartupSecurity._();

  static Future<void>? _inFlight;

  /// Device security check + screen-protection channel init.
  static Future<void> ensureInitialized() {
    final existing = _inFlight;
    if (existing != null) return existing;

    final future = _run();
    _inFlight = future;
    return future;
  }

  static Future<void> _run() async {
    await DeviceSecurityService.instance.evaluate();
    if (DeviceSecurityService.instance.isVirtualDevice) {
      debugPrint(
        '[AppStartupSecurity] virtual device — skipping screen protection',
      );
      return;
    }

    if (kAllowScreenshots) {
      debugPrint(
        '[AppStartupSecurity] ALLOW_SCREENSHOTS — skipping screen protection',
      );
      return;
    }

    try {
      await ScreenProtectionService.instance.start();
    } catch (error, stack) {
      // Do not mark protection as enabled (service leaves isStarted=false).
      // Native Activity still applies FLAG_SECURE in onCreate/onResume.
      debugPrint(
        '[AppStartupSecurity] screen protection channel failed: $error\n$stack',
      );
      _inFlight = null;
    }
  }
}
