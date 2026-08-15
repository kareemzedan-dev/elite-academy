import 'package:elite_academy/core/utils/assets_manager.dart';

class OnboardingPageData {
  const OnboardingPageData({
    required this.imageAsset,
    required this.titleKey,
    required this.highlightKey,
    required this.bodyKey,
  });

  final String imageAsset;
  final String titleKey;
  final String highlightKey;
  final String bodyKey;

  static const List<OnboardingPageData> pages = [
    OnboardingPageData(
      imageAsset: AssetsManager.onboarding1,
      titleKey: 'onboarding_1_title',
      highlightKey: 'onboarding_1_highlight',
      bodyKey: 'onboarding_1_body',
    ),
    OnboardingPageData(
      imageAsset: AssetsManager.onboarding2,
      titleKey: 'onboarding_2_title',
      highlightKey: 'onboarding_2_highlight',
      bodyKey: 'onboarding_2_body',
    ),
    OnboardingPageData(
      imageAsset: AssetsManager.onboarding3,
      titleKey: 'onboarding_3_title',
      highlightKey: 'onboarding_3_highlight',
      bodyKey: 'onboarding_3_body',
    ),
  ];
}
