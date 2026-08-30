import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';
import 'package:elite_academy/core/widgets/app_remote_image.dart';
import 'package:elite_academy/features/home/domain/entities/category_item.dart';

class CategoryCard extends StatelessWidget {
  const CategoryCard({
    super.key,
    required this.item,
    this.onTap,
    this.expand = false,
  });

  final CategoryItem item;
  final VoidCallback? onTap;

  /// When true, fills parent constraints (e.g. GridView cell).
  final bool expand;

  static const Color _countGold = Color(0xFFA68A64);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final width = AppSizes.w(100);
    final height = AppSizes.h(90);

    final card = Material(
      color: isDark ? colors.surface : ColorsManager.white,
      borderRadius: BorderRadius.circular(AppSizes.r20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.r20),
        child: Container(
          width: expand ? double.infinity : width,
          height: expand ? double.infinity : height,
          padding: EdgeInsets.symmetric(
            horizontal: AppSizes.p4,
            vertical: AppSizes.p4,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSizes.r20),
            color: isDark ? colors.surface : ColorsManager.white,
            boxShadow: [
              BoxShadow(
                color: ColorsManager.black.withValues(alpha: 0.05),
                blurRadius: AppSizes.w(10),
                offset: Offset(0, AppSizes.h(3)),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: AppSizes.w(28),
                height: AppSizes.w(28),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: item.accentColor.withValues(alpha: 0.16),
                ),
                alignment: Alignment.center,
                clipBehavior: Clip.antiAlias,
                child: _CategoryIcon(item: item),
              ),
              SizedBox(height: AppSizes.h(4)),
              Text(
                item.localizedName(context.locale),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: StylesManager.languageLabel(colors.onSurface)
                    .copyWith(fontSize: AppSizes.sp10, height: 1.1),
              ),
              SizedBox(height: AppSizes.h(8)),
              Text(
                'home_courses_count'.tr(args: ['${item.courseCount}']),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: StylesManager.subtitleRegular(_countGold)
                    .copyWith(fontSize: AppSizes.sp(9), height: 1.1),
              ),
            ],
          ),
        ),
      ),
    );

    if (expand) return card;
    return SizedBox(width: width, height: height, child: card);
  }
}

class _CategoryIcon extends StatelessWidget {
  const _CategoryIcon({required this.item});

  final CategoryItem item;

  @override
  Widget build(BuildContext context) {
    final remote = item.iconUrl?.trim();
    debugPrint(
      '[CategoryIconDebug] CategoryCard id=${item.id} '
      'iconUrl=${item.iconUrl} iconData=${item.iconData} '
      'iconAsset=${item.iconAsset}',
    );

    if (remote != null &&
        remote.isNotEmpty &&
        AppRemoteImage.isUsableNetworkUrl(remote)) {
      return Padding(
        padding: EdgeInsets.all(AppSizes.w(5)),
        child: Image.network(
          remote,
          width: AppSizes.sp14,
          height: AppSizes.sp14,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            debugPrint(
              '[CategoryIconDebug] Image.network ERROR id=${item.id} '
              'url=$remote error=$error',
            );
            // Prefer mapped IconData when present; never blank the slot.
            return _fallbackIcon();
          },
          loadingBuilder: (context, child, progress) {
            if (progress == null) {
              debugPrint(
                '[CategoryIconDebug] Image.network LOADED id=${item.id} '
                'url=$remote',
              );
              return child;
            }
            return SizedBox(
              width: AppSizes.sp14,
              height: AppSizes.sp14,
              child: CircularProgressIndicator(
                strokeWidth: 1.5,
                color: item.accentColor,
              ),
            );
          },
        ),
      );
    }

    if (item.iconAsset != null && item.iconAsset!.trim().isNotEmpty) {
      return AppAssetIcon(
        item.iconAsset!,
        size: AppSizes.sp14,
      );
    }

    return _fallbackIcon();
  }

  Widget _fallbackIcon() {
    return AppIcon(
      item.iconData ?? Icons.school_rounded,
      size: AppSizes.sp14,
      color: item.accentColor,
    );
  }
}
