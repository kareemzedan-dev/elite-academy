import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';

/// Keeps the process alive after Flutter / zone errors so iOS review
/// and users still see a running app instead of a native crash.
void installAppGuards() {
  FlutterError.onError = (details) {
    FlutterError.dumpErrorToConsole(details, forceReport: !kReleaseMode);
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Guarded platform error: $error\n$stack');
    return true;
  };

  ErrorWidget.builder = (details) {
    if (kDebugMode) {
      return ErrorWidget(details.exception);
    }
    return const ColoredBox(
      color: ColorsManager.background,
      child: SizedBox.expand(),
    );
  };
}

void reportGuardedError(Object error, StackTrace stack) {
  debugPrint('Guarded zone error: $error\n$stack');
}

/// Shown only when bootstrap itself fails (Firebase, DI, …).
class BootstrapFallbackApp extends StatelessWidget {
  const BootstrapFallbackApp({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: ColorsManager.primary,
          primary: ColorsManager.primary,
        ),
      ),
      home: Scaffold(
        backgroundColor: ColorsManager.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 48,
                    color: ColorsManager.primary,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'تعذر تشغيل التطبيق',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: ColorsManager.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Something went wrong while starting Elite Academy.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.45,
                      color: ColorsManager.gray,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: onRetry,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorsManager.primary,
                        foregroundColor: ColorsManager.white,
                      ),
                      child: const Text('إعادة المحاولة / Try again'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
