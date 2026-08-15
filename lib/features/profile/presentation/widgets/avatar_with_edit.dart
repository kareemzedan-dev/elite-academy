import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';

class AvatarWithEdit extends StatelessWidget {
  const AvatarWithEdit({
    super.key,
    required this.imageAsset,
    this.radius,
    this.onEdit,
  });

  final String imageAsset;
  final double? radius;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final resolvedRadius = radius ?? AppSizes.w(56);
    final diameter = resolvedRadius * 2;
    final editSize = AppSizes.w(28);
    final ringGap = AppSizes.w(3);
    final ringFill =
        context.isDarkMode ? colors.sheet : ColorsManager.white;

    return SizedBox(
      width: diameter + ringGap * 2,
      height: diameter + ringGap * 2,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            width: diameter + ringGap * 2,
            height: diameter + ringGap * 2,
            padding: EdgeInsets.all(ringGap),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: ringFill,
              border: Border.all(
                color: colors.tileBorder,
                width: AppSizes.w(1.2),
              ),
              boxShadow: [
                BoxShadow(
                  color: ColorsManager.black.withValues(alpha: 0.08),
                  blurRadius: AppSizes.w(12),
                  offset: Offset(0, AppSizes.h(3)),
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                imageAsset,
                width: diameter,
                height: diameter,
                fit: BoxFit.cover,
                matchTextDirection: false,
              ),
            ),
          ),
          if (onEdit != null)
            PositionedDirectional(
              // RTL start = right side of avatar (matches reference).
              start: 0,
              bottom: 0,
              child: Material(
                color: ColorsManager.transparent,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onEdit,
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: editSize + AppSizes.w(4),
                    height: editSize + AppSizes.w(4),
                    padding: EdgeInsets.all(AppSizes.w(2)),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: ringFill,
                    ),
                    // editIcon already includes the navy circle + pencil.
                    child: AppAssetIcon(
                      AssetsManager.editIcon,
                      size: editSize,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
