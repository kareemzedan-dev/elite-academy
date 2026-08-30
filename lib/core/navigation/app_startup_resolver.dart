import 'package:elite_academy/core/network/token_storage.dart';
import 'package:elite_academy/core/services/locale_service.dart';
import 'package:elite_academy/core/services/onboarding_service.dart';

/// Decides the first screen after splash based on persisted flags.
enum AppStartupTarget {
  language,
  onboarding,
  login,
  home,
}

class AppStartupResolver {
  AppStartupResolver._();

  /// Priority (first-launch order):
  /// 1. Language not selected → language
  /// 2. Onboarding incomplete → onboarding
  /// 3. No auth token → login
  /// 4. Otherwise → home
  static Future<AppStartupTarget> resolve(TokenStorage tokenStorage) async {
    final languageSelected = await LocaleService.isLanguageSelected();
    if (!languageSelected) {
      return AppStartupTarget.language;
    }

    final onboardingCompleted = await OnboardingService.isCompleted();
    if (!onboardingCompleted) {
      return AppStartupTarget.onboarding;
    }

    // Prefer a fresh read in case another flow cleared/saved the token.
    await tokenStorage.load();
    if (!tokenStorage.hasToken) {
      return AppStartupTarget.login;
    }

    return AppStartupTarget.home;
  }
}
