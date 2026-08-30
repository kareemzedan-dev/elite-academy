import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';
import 'package:elite_academy/core/widgets/app_remote_image.dart';
import 'package:elite_academy/features/home/domain/entities/continue_course.dart';

class ContinueLearningCard extends StatelessWidget {
  const ContinueLearningCard({
    super.key,
    required this.course,
    this.onTap,
  });

  final ContinueCourse course;
  final VoidCallback? onTap;

  static const Color _instructorGold = Color(0xFFA68A64);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Material(
      color: isDark ? colors.surface : ColorsManager.white,
      elevation: 0,
      borderRadius: BorderRadius.circular(AppSizes.r16),
      shadowColor: ColorsManager.shadow,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        child: Container(
          padding: EdgeInsets.all(AppSizes.p12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSizes.r16),
            color: isDark ? colors.surface : ColorsManager.white,
            boxShadow: [
              BoxShadow(
                color: ColorsManager.black.withValues(alpha: 0.06),
                blurRadius: AppSizes.w(14),
                offset: Offset(0, AppSizes.h(4)),
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSizes.r12),
                child: AppRemoteImage(
                  src: course.imageAsset,
                  width: AppSizes.w(78),
                  height: AppSizes.w(78),
                  fit: BoxFit.cover,
                  matchTextDirection: false,
                  titleHint: course.titleKey,
                  fallbackSeed: course.enrollmentId,
                ),
              ),
              SizedBox(width: AppSizes.p12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.titleKey.trOrRaw(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: StylesManager.languageLabel(colors.onSurface)
                          .copyWith(fontSize: AppSizes.sp14),
                    ),
                    SizedBox(height: AppSizes.h4),
                    Text(
                      course.instructorKey.trOrRaw(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: StylesManager.subtitleRegular(_instructorGold)
                          .copyWith(fontSize: AppSizes.sp12),
                    ),

                    SizedBox(height: AppSizes.h12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppSizes.rFull),
                      child: LinearProgressIndicator(
                        value: course.progress,
                        minHeight: AppSizes.h(5),
                        backgroundColor: colors.divider,
                        color: ColorsManager.primary,
                      ),
                    ),
                    SizedBox(height: AppSizes.h6),
                    Row(
                      children: [
                        Text(
                          'home_lectures_count'.tr(args: [
                            '${course.completedLectures}',
                            '${course.totalLectures}',
                          ]),
                          style: StylesManager.subtitleRegular(colors.subtitle)
                              .copyWith(fontSize: AppSizes.sp11),
                        ),
                        const Spacer(),
                        Text(
                          '${(course.progress * 100).round()}%',
                          style: StylesManager.subtitleRegular(colors.subtitle)
                              .copyWith(
                            fontSize: AppSizes.sp11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: AppSizes.p10),
              Container(
                width: AppSizes.w36,
                height: AppSizes.w36,
                decoration: const BoxDecoration(
                  color: ColorsManager.primary,
                  shape: BoxShape.circle,
                ),
                child: AppForwardIcon(
                  size: AppSizes.sp18,
                  color: ColorsManager.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
