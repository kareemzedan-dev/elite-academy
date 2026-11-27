import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:elite_academy/core/security/security_build_flags.dart';

/// App-wide screen / capture protection coordinator.
///
/// **Android:** native `FLAG_SECURE` via MethodChannel + Activity flags.
/// **iOS:** capture detection, screenshot warnings, app-switcher privacy cover.
class ScreenProtectionService extends ChangeNotifier {
  ScreenProtectionService._();

  static final ScreenProtectionService instance = ScreenProtectionService._();

  static const _methodChannel =
      MethodChannel('elite_academy/screen_protection');
  static const _eventChannel =
      EventChannel('elite_academy/screen_protection_events');

  StreamSubscription<dynamic>? _eventsSub;
  bool _started = false;
  bool _isScreenCaptured = false;
  bool _isAppObscured = false;
  int _screenshotEventCount = 0;
  int _captureBlockGeneration = 0;
  bool _androidSecureFlagConfirmed = false;

  bool get isScreenCaptured => _isScreenCaptured;
  bool get isAppObscured => _isAppObscured;
  int get screenshotEventCount => _screenshotEventCount;
  int get captureBlockGeneration => _captureBlockGeneration;

  bool get shouldHideSensitiveContent =>
      _isScreenCaptured || _isAppObscured;

  bool get shouldBlockPlayback => _isScreenCaptured;

  /// True only after Android [enableSecureFlag] returned success.
  bool get isAndroidSecureFlagActive =>
      !kIsWeb && Platform.isAndroid && _androidSecureFlagConfirmed;

  bool get isStarted => _started;

  /// Initializes native protection. Retries while the platform channel binds.
  /// Does **not** pretend success on [MissingPluginException].
  Future<void> start({int maxAttempts = 30}) async {
    if (_started) return;
    if (kIsWeb || kAllowScreenshots) {
      _started = true;
      return;
    }

    Object? lastError;
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      try {
        if (Platform.isAndroid) {
          final ok =
              await _methodChannel.invokeMethod<bool>('enableSecureFlag');
          if (ok != true) {
            throw PlatformException(
              code: 'secure_flag_failed',
              message: 'enableSecureFlag did not return true',
            );
          }
          _androidSecureFlagConfirmed = true;
          _started = true;
          debugPrint('[ScreenProtection] Android FLAG_SECURE enabled');
          return;
        }

        if (Platform.isIOS) {
          final captured =
              await _methodChannel.invokeMethod<bool>('isScreenCaptured');
          _isScreenCaptured = captured == true;
          if (_isScreenCaptured) {
            _captureBlockGeneration++;
          }

          _eventsSub ??= _eventChannel.receiveBroadcastStream().listen(
                _onNativeEvent,
                onError: (Object error, StackTrace stack) {
                  debugPrint('[ScreenProtection] event error: $error\n$stack');
                },
              );
          _started = true;
          debugPrint(
            '[ScreenProtection] iOS listeners ready '
            '(isCaptured=$_isScreenCaptured)',
          );
          return;
        }

        _started = true;
        return;
      } on MissingPluginException catch (error) {
        lastError = error;
        await Future<void>.delayed(const Duration(milliseconds: 50));
      } on PlatformException catch (error) {
        lastError = error;
        debugPrint('[ScreenProtection] platform error: $error');
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    }

    // Do not mark as started / protected — surface the failure clearly.
    debugPrint(
      '[ScreenProtection] FAILED to bind MethodChannel '
      'elite_academy/screen_protection after $maxAttempts attempts: $lastError',
    );
    throw StateError(
      'Screen protection MethodChannel unavailable: $lastError',
    );
  }

  void setAppObscured(bool obscured) {
    if (_isAppObscured == obscured) return;
    _isAppObscured = obscured;
    debugPrint('[ScreenProtection] app obscured → $obscured');

    if (Platform.isIOS) {
      unawaited(_syncNativePrivacyCover(obscured));
    }
    notifyListeners();
  }

  Future<void> _syncNativePrivacyCover(bool show) async {
    try {
      await _methodChannel.invokeMethod<void>(
        show ? 'showPrivacyCover' : 'hidePrivacyCover',
      );
    } catch (error) {
      debugPrint('[ScreenProtection] privacy cover sync failed: $error');
    }
  }

  void _onNativeEvent(dynamic event) {
    if (event is! Map) return;
    final type = event['type']?.toString();
    switch (type) {
      case 'captureState':
        final captured = event['isCaptured'] == true;
        if (_isScreenCaptured == captured) return;
        _isScreenCaptured = captured;
        if (captured) {
          _captureBlockGeneration++;
        }
        debugPrint(
          '[ScreenProtection] iOS capture state → isCaptured=$captured '
          '(generation=$_captureBlockGeneration)',
        );
        notifyListeners();
      case 'screenshot':
        _screenshotEventCount += 1;
        debugPrint(
          '[ScreenProtection] iOS screenshot detected '
          '(count=$_screenshotEventCount) — OS cannot block screenshots',
        );
        notifyListeners();
    }
  }

  Future<void> refreshCaptureState() async {
    if (kIsWeb || !Platform.isIOS) return;
    try {
      final captured =
          await _methodChannel.invokeMethod<bool>('isScreenCaptured');
      final next = captured == true;
      if (next == _isScreenCaptured) return;
      _isScreenCaptured = next;
      if (next) {
        _captureBlockGeneration++;
      }
      notifyListeners();
    } catch (error) {
      debugPrint('[ScreenProtection] refresh failed: $error');
    }
  }

  Future<void> disposeService() async {
    await _eventsSub?.cancel();
    _eventsSub = null;
    _started = false;
    _androidSecureFlagConfirmed = false;
  }
}
