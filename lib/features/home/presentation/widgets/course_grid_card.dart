import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/app_remote_image.dart';
import 'package:elite_academy/features/home/domain/entities/course_card_data.dart';
import 'package:elite_academy/features/home/presentation/widgets/course_image_curve_clipper.dart';

/// Shared course card used on Home (featured/recommended), catalog, favorites.
///
/// Image and favorite area are independent:
/// - Image: clipped with a large concave scoop (grey carve behind)
/// - Favorite: disc in the scoop; heart centered inside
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

  static double get _cardRadius => AppSizes.r28;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final cardBg = isDark ? colors.surface : ColorsManager.white;
    final carveBg =
        isDark ? colors.surface.withValues(alpha: 0.85) : ColorsManager.background;
    final radius = _cardRadius;

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.black.withValues(alpha: 0.06),
            blurRadius: AppSizes.w(12),
            offset: Offset(0, AppSizes.h(3)),
          ),
        ],
      ),
      child: Material(
        color: cardBg,
        elevation: 0,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: shape,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 54,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // Keep curve as-is; size/place heart inside the grey scoop.
                    final shortest = constraints.biggest.shortestSide;
                    final cut = shortest * 0.70;
                    final favoriteSize = (cut * 0.34).clamp(28.0, 42.0);
                    final favoritePad = (cut * 0.08).clamp(6.0, 12.0);

                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        Positioned.fill(
                          child: ColoredBox(color: carveBg),
                        ),
                        Positioned.fill(
                          child: ClipPath(
                            clipper: CourseImageCurveClipper(
                              cornerRadius: radius,
                              cutFraction: 0.70,
                            ),
                            child: SizedBox.expand(
                              child: AppRemoteImage(
                                key: ValueKey<String>(
                                  'course-img-${course.id ?? course.imageAsset}',
                                ),
                                src: course.imageAsset,
                                fit: BoxFit.cover,
                                matchTextDirection: false,
                                categoryId: course.categoryId,
                                titleHint: course.titleKey,
                                fallbackSeed: course.id,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: favoritePad,
                          left: favoritePad,
                          child: _FavoriteArea(
                            size: favoriteSize,
                            isFavorite: course.isFavorite,
                            background: carveBg,
                            onTap: onFavoriteTap,
                          ),
                        ),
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
                    );
                  },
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
                            style:
                                StylesManager.subtitleRegular(colors.subtitle)
                                    .copyWith(fontSize: AppSizes.sp11),
                          ),
                        ],
                      ),
                      SizedBox(height: AppSizes.h6),
                      Expanded(
                        child: Text(
                          course.titleKey.trOrRaw(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: StylesManager.languageLabel(colors.onSurface)
                              .copyWith(fontSize: AppSizes.sp13, height: 1.3),
                        ),
                      ),
                      Text(
                        _ctaLabel(),
                        style: StylesManager.languageLabel(
                          course.isCompleted
                              ? colors.subtitle
                              : course.isEnrolled
                                  ? ColorsManager.primary
                                  : _priceGold,
                        ).copyWith(fontSize: AppSizes.sp13),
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

  String _ctaLabel() {
    if (course.isCompleted) return 'learning_status_completed'.tr();
    if (course.isEnrolled) return 'home_continue_learning'.tr();
    return 'home_price_jod'.tr(args: [course.price]);
  }
}

/// Large white favorite disc — separate from the image; heart is only the icon.
class _FavoriteArea extends StatelessWidget {
  const _FavoriteArea({
    required this.size,
    required this.isFavorite,
    required this.background,
    this.onTap,
  });

  final double size;
  final bool isFavorite;
  final Color background;
  final VoidCallback? onTap;

  static const Color _lovedBackground = Color(0xFFFFE4EC);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isFavorite ? _lovedBackground : background,
      elevation: 0,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox.square(
          dimension: size,
          child: Center(
            child: isFavorite
                ? Icon(
                    Icons.favorite_rounded,
                    size: size * 0.70,
                    color: ColorsManager.error,
                  )
                : AppAssetIcon(
                    AssetsManager.heartIcon,
                    size: size * 0.70,
                    color: const Color(0xFFB0B0B0),
                  ),
          ),
        ),
      ),
    );
  }
}
