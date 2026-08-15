import 'package:flutter/material.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';

/// Shared pill filter chip used across feature filter rows.
class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Material(
      color: isSelected
          ? ColorsManager.otpActiveBorder
          : (context.isDarkMode ? colors.surface : ColorsManager.white),
      borderRadius: BorderRadius.circular(AppSizes.rFull),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.rFull),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppSizes.p16,
            vertical: AppSizes.p8,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSizes.rFull),
            border: isSelected ? null : Border.all(color: colors.tileBorder),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: StylesManager.subtitleRegular(
              isSelected ? ColorsManager.white : colors.subtitle,
            ).copyWith(
              fontSize: AppSizes.sp13,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
