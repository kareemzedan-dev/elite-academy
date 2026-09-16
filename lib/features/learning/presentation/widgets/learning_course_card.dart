import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';
import 'package:elite_academy/core/widgets/app_remote_image.dart';
import 'package:elite_academy/features/learning/domain/entities/learning_course.dart';

class LearningCourseCard extends StatelessWidget {
  const LearningCourseCard({
    super.key,
    required this.course,
    required this.onFavorite,
    this.onTap,
  });

  final LearningCourse course;
  final VoidCallback onFavorite;
  final VoidCallback? onTap;

  static const Color _badgeBrown = Color(0xFF8B7355);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Material(
      color: isDark ? colors.surface : ColorsManager.white,
      elevation: 0,
      borderRadius: BorderRadius.circular(AppSizes.r16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        child: Container(
          padding: EdgeInsets.all(AppSizes.p12),
          decoration: BoxDecoration(
            color: isDark ? colors.surface : ColorsManager.white,
            borderRadius: BorderRadius.circular(AppSizes.r16),
            boxShadow: [
              BoxShadow(
                color: ColorsManager.black.withValues(alpha: 0.06),
                blurRadius: AppSizes.w(12),
                offset: Offset(0, AppSizes.h(3)),
              ),
            ],
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _CourseThumb(
                  course: course,
                  onFavorite: onFavorite,
                  badgeColor: _badgeBrown,
                ),
                SizedBox(width: AppSizes.p12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          AppAssetIcon(
                            AssetsManager.starIcon,
                            size: AppSizes.sp13,
                            color: ColorsManager.accent,
                          ),
                          SizedBox(width: AppSizes.p4),
                          Text(
                            context.tr(
                              'learning_rating',
                              args: [
                                course.rating.toStringAsFixed(1),
                                course.maxRating.toStringAsFixed(1),
                              ],
                            ),
                            style: StylesManager.languageLabel(colors.onSurface)
                                .copyWith(
                              fontSize: AppSizes.sp12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: AppSizes.h8),
                      Text(
                        context.displayText(course.titleKey),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: StylesManager.languageLabel(colors.onSurface)
                            .copyWith(
                          fontSize: AppSizes.sp14,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                        ),
                      ),
                      const Spacer(),
                      if (course.isCompleted)
                        const _CompletedStatus()
                      else
                        _ProgressStatus(progress: course.progress),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CourseThumb extends StatelessWidget {
  const _CourseThumb({
    required this.course,
    required this.onFavorite,
    required this.badgeColor,
  });

  final LearningCourse course;
  final VoidCallback onFavorite;
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSizes.w(118),
      height: AppSizes.h(100),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSizes.r12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            AppRemoteImage(
              src: course.imageAsset,
              fit: BoxFit.cover,
              matchTextDirection: false,
              titleHint: course.titleKey,
              fallbackSeed: course.courseId.isNotEmpty
                  ? course.courseId
                  : course.id,
            ),
            PositionedDirectional(
              top: AppSizes.p8,
              start: AppSizes.p8,
              child: Material(
                color: ColorsManager.white,
                elevation: 1,
                shadowColor: ColorsManager.black.withValues(alpha: 0.12),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onFavorite,
                  child: SizedBox(
                    width: AppSizes.w(30),
                    height: AppSizes.w(30),
                    child: Center(
                      child: course.isFavorite
                          ? Icon(
                              Icons.favorite_rounded,
                              size: AppSizes.sp15,
                              color: ColorsManager.error,
                            )
                          : AppAssetIcon(
                              AssetsManager.heartIcon,
                              size: AppSizes.sp15,
                              color: const Color(0xFFB0B0B0),
                            ),
                    ),
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              start: AppSizes.p8,
              bottom: AppSizes.p8,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSizes.p8,
                  vertical: AppSizes.p4,
                ),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(AppSizes.rFull),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppAssetIcon(
                      AssetsManager.videoBadgeIcon,
                      size: AppSizes.sp12,
                      color: ColorsManager.white,
                    ),
                    SizedBox(width: AppSizes.p4),
                    Text(
                      context.tr(
                        'learning_lectures_badge',
                        args: ['${course.lecturesCount}'],
                      ),
                      style: StylesManager.subtitleRegular(ColorsManager.white)
                          .copyWith(
                        fontSize: AppSizes.sp10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressStatus extends StatelessWidget {
  const _ProgressStatus({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final percent = (progress * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.rFull),
          child: LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            minHeight: AppSizes.h(5),
            backgroundColor: const Color(0xFFE8E8E8),
            color: ColorsManager.primary,
          ),
        ),
        SizedBox(height: AppSizes.h6),
        Text(
          context.tr('learning_progress_label', args: ['$percent']),
          style: StylesManager.subtitleRegular(colors.subtitle).copyWith(
            fontSize: AppSizes.sp11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _CompletedStatus extends StatelessWidget {
  const _CompletedStatus();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppIcon(
          Icons.check_circle,
          size: AppSizes.sp18,
          color: ColorsManager.success,
        ),
        SizedBox(width: AppSizes.p6),
        Text(
          context.tr('learning_status_completed'),
          style: StylesManager.subtitleRegular(ColorsManager.success).copyWith(
            fontSize: AppSizes.sp13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
