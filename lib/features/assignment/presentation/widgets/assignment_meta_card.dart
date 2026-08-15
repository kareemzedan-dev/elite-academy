import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';

/// Compact meta tile (deadline / max grade) used on assignment screens.
class AssignmentMetaCard extends StatelessWidget {
  const AssignmentMetaCard({
    super.key,
    required this.icon,
    required this.labelKey,
    required this.value,
  });

  final IconData icon;
  final String labelKey;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.p10,
        vertical: AppSizes.h12,
      ),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : ColorsManager.white,
        borderRadius: BorderRadius.circular(AppSizes.r12),
        border: Border.all(color: colors.tileBorder),
      ),
      child: Row(
        children: [
          Container(
            width: AppSizes.w(32),
            height: AppSizes.w(32),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: ColorsManager.otpActiveFill.withValues(alpha: 0.65),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: AppSizes.sp16,
              color: ColorsManager.otpActiveBorder,
            ),
          ),
          SizedBox(width: AppSizes.p8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr(labelKey),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: StylesManager.subtitleRegular(colors.subtitle)
                      .copyWith(fontSize: AppSizes.sp11),
                ),
                SizedBox(height: AppSizes.h4),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: StylesManager.languageLabel(
                    ColorsManager.otpActiveBorder,
                  ).copyWith(
                    fontSize: AppSizes.sp12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
