import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Native virtual-device gate (Android emulator / iOS Simulator).
///
/// Call [evaluate] as early as possible during bootstrap — before restoring
/// sessions or loading course content. Screenshot / capture protection is
/// separate and remains active on real devices.
class DeviceSecurityService {
  DeviceSecurityService._();

  static final DeviceSecurityService instance = DeviceSecurityService._();

  static const MethodChannel _channel =
      MethodChannel('elite_academy/device_security');

  bool _evaluated = false;
  bool _isEmulator = false;
  bool _isSimulator = false;
  bool _isVirtualDevice = false;

  bool get hasEvaluated => _evaluated;
  bool get isEmulator => _isEmulator;
  bool get isSimulator => _isSimulator;
  bool get isVirtualDevice => _isVirtualDevice;

  /// Queries native detectors. Retries briefly while the platform channel
  /// finishes registering. Safe to call multiple times (cached after success).
  Future<void> evaluate({int maxAttempts = 25}) async {
    if (_evaluated) return;

    if (kIsWeb) {
      _markResult(isEmulator: false, isSimulator: false);
      return;
    }

    Object? lastError;
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      try {
        final raw = await _channel.invokeMethod<dynamic>('checkVirtualDevice');
        if (raw is Map) {
          final isEmulator = raw['isEmulator'] == true;
          final isSimulator = raw['isSimulator'] == true;
          _markResult(
            isEmulator: isEmulator,
            isSimulator: isSimulator,
            isVirtualDevice: raw['isVirtualDevice'] == true ||
                isEmulator ||
                isSimulator,
          );
          return;
        }

        if (Platform.isAndroid) {
          final emulator =
              await _channel.invokeMethod<bool>('isEmulator') == true;
          _markResult(isEmulator: emulator, isSimulator: false);
          return;
        }

        if (Platform.isIOS) {
          final simulator =
              await _channel.invokeMethod<bool>('isSimulator') == true;
          _markResult(isEmulator: false, isSimulator: simulator);
          return;
        }

        _markResult(isEmulator: false, isSimulator: false);
        return;
      } on MissingPluginException catch (error) {
        lastError = error;
        await Future<void>.delayed(const Duration(milliseconds: 40));
      } on PlatformException catch (error) {
        lastError = error;
        debugPrint('[DeviceSecurity] platform error: $error');
        break;
      }
    }

    debugPrint(
      '[DeviceSecurity] channel unavailable after retries: $lastError',
    );
    if (kReleaseMode && lastError is! MissingPluginException) {
      _markResult(isEmulator: true, isSimulator: true);
      return;
    }
    _markResult(isEmulator: false, isSimulator: false);
  }

  void _markResult({
    required bool isEmulator,
    required bool isSimulator,
    bool? isVirtualDevice,
  }) {
    _isEmulator = isEmulator;
    _isSimulator = isSimulator;
    _isVirtualDevice = isVirtualDevice ?? (isEmulator || isSimulator);
    _evaluated = true;
    debugPrint(
      '[DeviceSecurity] evaluated → isEmulator=$_isEmulator '
      'isSimulator=$_isSimulator isVirtualDevice=$_isVirtualDevice',
    );
  }
}
