import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/features/home/domain/entities/course_card_data.dart';

class CourseGridCard extends StatelessWidget {
  const CourseGridCard({
    super.key,
    required this.course,
    this.onTap,
    this.onFavoriteTap,
  });

  final CourseCardData course;
  final VoidCallback? onTap;
  final VoidCallback? onFavoriteTap;

  static const Color _priceGold = Color(0xFFA68A64);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Material(
      color: isDark ? colors.surface : ColorsManager.white,
      borderRadius: BorderRadius.circular(AppSizes.r20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.r20),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSizes.r20),
            color: isDark ? colors.surface : ColorsManager.white,
            boxShadow: [
              BoxShadow(
                color: ColorsManager.black.withValues(alpha: 0.06),
                blurRadius: AppSizes.w(12),
                offset: Offset(0, AppSizes.h(3)),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 54,
                // Clip image + overlays together so the heart follows the
                // card's top curve instead of floating inside a padded box.
                child: ClipRRect(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppSizes.r20),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    clipBehavior: Clip.hardEdge,
                    children: [
                      Image.asset(
                        course.imageAsset,
                        fit: BoxFit.cover,
                        matchTextDirection: false,
                      ),
                      // Heart: flush to the physical top-left curve.
                      Positioned(
                        top: AppSizes.w(2),
                        left: AppSizes.w(2),
                        child: Material(
                          color: ColorsManager.white,
                          shape: const CircleBorder(),
                          elevation: 0,
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: onFavoriteTap,
                            child: SizedBox.square(
                              dimension: AppSizes.iconField + AppSizes.p6,
                              child: Center(
                                child: AppAssetIcon(
                                  AssetsManager.heartIcon,
                                  size: AppSizes.iconField,
                                  color: course.isFavorite
                                      ? ColorsManager.error
                                      : const Color(0xFF898A8A),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Badge: visual top-right in reference.
                      if (course.isBestSeller)
                        Positioned(
                          top: AppSizes.p8,
                          right: AppSizes.p8,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppSizes.p8,
                              vertical: AppSizes.p4,
                            ),
                            decoration: BoxDecoration(
                              color: ColorsManager.otpActiveBorder,
                              borderRadius:
                                  BorderRadius.circular(AppSizes.rFull),
                            ),
                            child: Text(
                              'home_best_seller'.tr(),
                              style: StylesManager.subtitleRegular(
                                ColorsManager.white,
                              ).copyWith(
                                fontSize: AppSizes.sp10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 46,
                child: Padding(
                  padding: EdgeInsets.all(AppSizes.p10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          AppAssetIcon(
                            AssetsManager.starIcon,
                            size: AppSizes.sp12,
                            color: ColorsManager.accent,
                          ),
                          SizedBox(width: AppSizes.p4),
                          Text(
                            '${course.rating.toStringAsFixed(1)} / ${course.reviews.toStringAsFixed(1)}',
                            style: StylesManager.subtitleRegular(colors.subtitle)
                                .copyWith(fontSize: AppSizes.sp11),
                          ),
                        ],
                      ),
                      SizedBox(height: AppSizes.h6),
                      Expanded(
                        child: Text(
                          course.titleKey.tr(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: StylesManager.languageLabel(colors.onSurface)
                              .copyWith(fontSize: AppSizes.sp13, height: 1.3),
                        ),
                      ),
                      Text(
                        'home_price_jod'.tr(args: [course.price]),
                        style: StylesManager.languageLabel(_priceGold)
                            .copyWith(fontSize: AppSizes.sp13),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
