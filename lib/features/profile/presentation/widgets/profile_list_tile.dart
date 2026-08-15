import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';
import 'package:elite_academy/features/profile/presentation/widgets/profile_icon_badge.dart';

class ProfileListTile extends StatelessWidget {
  const ProfileListTile({
    super.key,
    required this.title,
    this.iconAsset,
    this.iconData,
    this.onTap,
    this.trailing,
    this.titleColor,
    this.iconColor,
    this.badgeColor,
    this.showDivider = false,
  }) : assert(iconAsset != null || iconData != null);

  final String title;
  final String? iconAsset;
  final IconData? iconData;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Color? titleColor;
  final Color? iconColor;
  final Color? badgeColor;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSizes.p16,
              vertical: AppSizes.h14,
            ),
            child: Row(
              children: [
                ProfileIconBadge(
                  asset: iconAsset,
                  iconData: iconData,
                  iconColor: iconColor,
                  backgroundColor: badgeColor,
                ),
                SizedBox(width: AppSizes.p12),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: StylesManager.languageLabel(
                      titleColor ?? colors.onSurface,
                    ).copyWith(
                      fontSize: AppSizes.sp14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                trailing ??
                    AppIcon(
                      Directionality.of(context) == ui.TextDirection.rtl
                          ? Icons.chevron_left
                          : Icons.chevron_right,
                      size: AppSizes.sp20,
                      color: colors.subtitle,
                    ),
              ],
            ),
          ),
        ),
        if (showDivider)
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: AppSizes.w(68),
              end: AppSizes.p16,
            ),
            child: Divider(
              height: 1,
              thickness: AppSizes.h(1),
              color: colors.divider,
            ),
          ),
      ],
    );
  }
}
