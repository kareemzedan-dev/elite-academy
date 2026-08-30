import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/security/screen_protection_overlay.dart';
import 'package:elite_academy/core/security/screen_protection_service.dart';

/// Global wrapper that:
/// - Shows a privacy overlay while screen capture is active
/// - Shows a solid cover while the app is inactive (app-switcher privacy)
/// - Warns on screenshot detection (iOS cannot block screenshots)
class ScreenProtectionScope extends StatefulWidget {
  const ScreenProtectionScope({
    super.key,
    required this.child,
    this.scaffoldMessengerKey,
  });

  final Widget child;
  final GlobalKey<ScaffoldMessengerState>? scaffoldMessengerKey;

  @override
  State<ScreenProtectionScope> createState() => _ScreenProtectionScopeState();
}

class _ScreenProtectionScopeState extends State<ScreenProtectionScope>
    with WidgetsBindingObserver {
  final ScreenProtectionService _service = ScreenProtectionService.instance;
  int _lastScreenshotCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _lastScreenshotCount = _service.screenshotEventCount;
    _service.addListener(_onProtectionChanged);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _service.removeListener(_onProtectionChanged);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        _service.setAppObscured(true);
      case AppLifecycleState.resumed:
        _service.setAppObscured(false);
        _service.refreshCaptureState();
    }
  }

  void _onProtectionChanged() {
    if (!mounted) return;

    final count = _service.screenshotEventCount;
    if (count > _lastScreenshotCount) {
      _lastScreenshotCount = count;
      _showScreenshotWarning();
    }

    setState(() {});
  }

  void _showScreenshotWarning() {
    // Avoid leaking snackbars under the privacy cover while obscured.
    if (_service.shouldHideSensitiveContent) return;

    final messenger = widget.scaffoldMessengerKey?.currentState ??
        ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(context.tr('screen_protection_screenshot_warning')),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final captured = _service.isScreenCaptured;
    final obscured = _service.isAppObscured;

    // Capture overlay takes priority (includes user-facing message).
    final ScreenProtectionOverlayMode? mode = captured
        ? ScreenProtectionOverlayMode.screenCapture
        : (obscured ? ScreenProtectionOverlayMode.appSwitcher : null);

    return Stack(
      fit: StackFit.expand,
      children: [
        // Hide underlying subtree from hit-testing / semantics while covered.
        ExcludeSemantics(
          excluding: mode != null,
          child: IgnorePointer(
            ignoring: mode != null,
            child: widget.child,
          ),
        ),
        if (mode != null)
          Positioned.fill(
            child: ScreenProtectionOverlay(mode: mode),
          ),
      ],
    );
  }
}
