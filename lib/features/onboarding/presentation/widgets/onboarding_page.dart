import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/features/onboarding/domain/entities/onboarding_page_data.dart';
import 'package:elite_academy/features/onboarding/presentation/widgets/onboarding_content.dart';
import 'package:elite_academy/features/onboarding/presentation/widgets/onboarding_image.dart';
import 'package:elite_academy/features/onboarding/presentation/widgets/onboarding_indicator.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    super.key,
    required this.page,
    required this.pageCount,
    required this.currentIndex,
  });

  final OnboardingPageData page;
  final int pageCount;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: AppSizes.p24,
        end: AppSizes.p24,
        top: AppSizes.h24,
      ),
      child: Column(
        children: [
          OnboardingImage(assetPath: page.imageAsset),
          SizedBox(height: AppSizes.h24),
          OnboardingContent(page: page),
          SizedBox(height: AppSizes.h24),
          OnboardingIndicator(
            count: pageCount,
            currentIndex: currentIndex,
          ),
          SizedBox(height: AppSizes.h16),
        ],
      ),
    );
  }
}

class OnboardingBackButton extends StatelessWidget {
  const OnboardingBackButton({
    super.key,
    required this.onPressed,
  });

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return SafeArea(
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: AppSizes.p16,
            top: AppSizes.p8,
          ),
          child: Material(
            color: isDark
                ? colors.surface
                : colors.buttonBackground.withValues(alpha: 0.92),
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              child: SizedBox(
                width: AppSizes.w40,
                height: AppSizes.w40,
                child: Icon(
                  Icons.arrow_back,
                  color: isDark ? colors.onSurface : colors.buttonForeground,
                  size: AppSizes.sp22,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
