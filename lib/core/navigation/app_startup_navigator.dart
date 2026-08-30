import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/navigation/app_startup_resolver.dart';
import 'package:elite_academy/core/network/token_storage.dart';
import 'package:elite_academy/core/security/device_security_service.dart';
import 'package:elite_academy/core/security/virtual_device_blocked_view.dart';
import 'package:elite_academy/features/authentication/presentation/views/login_view.dart';
import 'package:elite_academy/features/home/presentation/views/main_shell_view.dart';
import 'package:elite_academy/features/language/presentation/views/select_language_view.dart';
import 'package:elite_academy/features/onboarding/presentation/views/onboarding_view.dart';

/// Routes from splash (and between first-launch steps) using persisted state.
class AppStartupNavigator {
  AppStartupNavigator._();

  static Future<void> openInitial(BuildContext context) async {
    if (DeviceSecurityService.instance.isVirtualDevice) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => const VirtualDeviceBlockedView(),
        ),
        (_) => false,
      );
      return;
    }

    final tokenStorage = context.read<TokenStorage>();
    final navigator = Navigator.of(context);
    final target = await AppStartupResolver.resolve(tokenStorage);
    _replaceWith(navigator, target);
  }

  /// Re-resolves after a first-launch step is completed (onboarding / language).
  static Future<void> continueFlow(BuildContext context) => openInitial(context);

  static void _replaceWith(NavigatorState navigator, AppStartupTarget target) {
    navigator.pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (routeContext) => switch (target) {
          AppStartupTarget.language => SelectLanguageView(
              onContinueSuccess: () => continueFlow(routeContext),
            ),
          AppStartupTarget.onboarding => OnboardingView(
              onFinished: () => continueFlow(routeContext),
            ),
          AppStartupTarget.login => const LoginView(),
          AppStartupTarget.home => const MainShellView(),
        },
      ),
      (_) => false,
    );
  }
}
