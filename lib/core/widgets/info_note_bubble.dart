import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';

/// Soft info bubble using Primary / Primary 10% from the design system.
class InfoNoteBubble extends StatelessWidget {
  const InfoNoteBubble({
    super.key,
    required this.text,
    this.textAlign = TextAlign.start,
  });

  final String text;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final colors = context.appColors;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.p16,
        vertical: AppSizes.p14,
      ),
      decoration: BoxDecoration(
        color: isDark
            ? ColorsManager.primary.withValues(alpha: 0.22)
            : ColorsManager.primary10,
        borderRadius: BorderRadius.circular(AppSizes.r16),
      ),
      child: Text(
        text,
        textAlign: textAlign,
        style: StylesManager.subtitleRegular(
          isDark ? colors.subtitle : ColorsManager.primary,
        ).copyWith(
          fontSize: AppSizes.sp12,
          height: 1.45,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
