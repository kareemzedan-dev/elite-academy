import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';

class ProfileSection extends StatelessWidget {
  const ProfileSection({
    super.key,
    this.titleKey,
    required this.child,
    this.muted = false,
  });

  final String? titleKey;
  final Widget child;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (titleKey != null)
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: AppSizes.p4,
              bottom: AppSizes.h8,
            ),
            child: Text(
              titleKey!.tr(),
              style: StylesManager.subtitleRegular(colors.subtitle).copyWith(
                fontSize: AppSizes.sp13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: isDark
                ? colors.surface
                : (muted ? ColorsManager.lightGray : ColorsManager.white),
            borderRadius: BorderRadius.circular(AppSizes.r20),
            boxShadow: [
              BoxShadow(
                color: ColorsManager.black.withValues(alpha: 0.04),
                blurRadius: AppSizes.w(12),
                offset: Offset(0, AppSizes.h(2)),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: child,
        ),
      ],
    );
  }
}
