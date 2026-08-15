import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';

class OnboardingIndicator extends StatelessWidget {
  const OnboardingIndicator({
    super.key,
    required this.count,
    required this.currentIndex,
  });

  final int count;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final isActive = index == currentIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeInOut,
          margin: EdgeInsets.symmetric(horizontal: AppSizes.p4),
          width: isActive ? AppSizes.w(28) : AppSizes.w(8),
          height: AppSizes.w(8),
          decoration: BoxDecoration(
            color: isActive ? colors.accent : colors.handle,
            borderRadius: BorderRadius.circular(AppSizes.rFull),
          ),
        );
      }),
    );
  }
}
