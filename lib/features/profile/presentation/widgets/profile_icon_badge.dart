import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';

class ProfileIconBadge extends StatelessWidget {
  const ProfileIconBadge({
    super.key,
    this.asset,
    this.iconData,
    this.iconColor,
    this.backgroundColor,
    this.size,
    this.iconSize,
  }) : assert(asset != null || iconData != null);

  final String? asset;
  final IconData? iconData;
  final Color? iconColor;
  final Color? backgroundColor;
  final double? size;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final dimension = size ?? AppSizes.w(40);
    final resolvedIconSize = iconSize ?? AppSizes.iconAction;
    final resolvedColor = iconColor ?? colors.onSurface;

    return Container(
      width: dimension,
      height: dimension,
      decoration: BoxDecoration(
        color: backgroundColor ??
            (isDark ? colors.surface : const Color(0xFFF0F2F5)),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: iconData != null
          ? Icon(iconData, size: resolvedIconSize, color: resolvedColor)
          : AppAssetIcon(
              asset!,
              size: resolvedIconSize,
              color: resolvedColor,
            ),
    );
  }
}
