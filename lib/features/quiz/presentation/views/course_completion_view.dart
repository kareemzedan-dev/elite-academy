import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/secondary_button.dart';
import 'package:elite_academy/features/certificate/presentation/views/certificate_view.dart';
import 'package:elite_academy/features/certificate/presentation/widgets/rating_thanks_sheet.dart';
import 'package:elite_academy/features/course_home/domain/entities/course_home_data.dart';
import 'package:elite_academy/features/course_home/presentation/widgets/course_rating_sheet.dart';

class CourseCompletionView extends StatelessWidget {
  const CourseCompletionView({
    super.key,
    this.courseId,
    this.courseTitle,
    this.homeData,
  });

  static const String routeName = '/course-completion';

  final String? courseId;
  final String? courseTitle;
  final CourseHomeData? homeData;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final isRtl = Directionality.of(context) == ui.TextDirection.rtl;

    return FeatureSheetScaffold(
      title: context.tr('quiz_result_title'),
      backStyle: FeatureBackStyle.navy,
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsetsDirectional.only(
            start: AppSizes.p20,
            end: AppSizes.p20,
            top: AppSizes.h24,
            bottom: AppSizes.h24,
          ),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(AppSizes.p20),
            decoration: BoxDecoration(
              color: isDark ? colors.surface : ColorsManager.white,
              borderRadius: BorderRadius.circular(AppSizes.r28),
              boxShadow: [
                BoxShadow(
                  color: ColorsManager.black.withValues(alpha: 0.06),
                  blurRadius: AppSizes.w(16),
                  offset: Offset(0, AppSizes.h(4)),
                ),
              ],
            ),
            child: Column(
              children: [
                Image.asset(
                  AssetsManager.courseCompletionIllustration,
                  height: AppSizes.h(160),
                  fit: BoxFit.contain,
                  matchTextDirection: false,
                ),
                SizedBox(height: AppSizes.h20),
                Text(
                  context.tr('course_completion_title'),
                  textAlign: TextAlign.center,
                  style: StylesManager.languageLabel(colors.onSurface).copyWith(
                    fontSize: AppSizes.sp18,
                    fontWeight: FontWeight.w800,
                    height: 1.35,
                  ),
                ),
                SizedBox(height: AppSizes.h10),
                Text(
                  context.tr(
                    'course_completion_body',
                    args: [
                      (courseTitle ?? '').trim().isEmpty
                          ? context.tr('certificate_title')
                          : courseTitle!,
                    ],
                  ),
                  textAlign: TextAlign.center,
                  style: StylesManager.subtitleRegular(colors.subtitle).copyWith(
                    fontSize: AppSizes.sp13,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: AppSizes.h24),
                PrimaryButton(
                  label: context.tr('course_completion_rate'),
                  leading: isRtl
                      ? null
                      : AppAssetIcon(
                          AssetsManager.starIcon,
                          size: AppSizes.sp18,
                          color: ColorsManager.white,
                        ),
                  trailing: isRtl
                      ? AppAssetIcon(
                          AssetsManager.starIcon,
                          size: AppSizes.sp18,
                          color: ColorsManager.white,
                        )
                      : null,
                  onPressed: () {
                    CourseRatingSheet.show(
                      context,
                      data: homeData ??
                          CourseHomeData(
                            titleKey: courseTitle ?? '',
                            imageAsset: '',
                            progress: 1,
                            completedLessons: 0,
                            totalLessons: 0,
                            aboutKey: '',
                            rating: 0,
                            userRating: 0,
                            lecturesCount: 0,
                            hoursCount: 0,
                            stats: const [],
                            sections: const [],
                            courseId: courseId,
                            isCompleted: true,
                          ),
                      initialRating: 0,
                      onSubmitted: (_) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (context.mounted) {
                            RatingThanksSheet.show(
                              context,
                              courseId: courseId,
                              courseTitle: courseTitle,
                            );
                          }
                        });
                      },
                    );
                  },
                ),
                SizedBox(height: AppSizes.h12),
                SecondaryButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => CertificateView(
                          courseId: courseId,
                          courseTitle: courseTitle,
                        ),
                      ),
                    );
                  },
                  child: Directionality(
                    textDirection: ui.TextDirection.ltr,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: AppSizes.w(28),
                          height: AppSizes.w(28),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color:
                                ColorsManager.primary.withValues(alpha: 0.08),
                            shape: BoxShape.circle,
                          ),
                          child: AppAssetIcon(
                            AssetsManager.eyeIcon,
                            size: AppSizes.sp14,
                            color: ColorsManager.primary,
                          ),
                        ),
                        SizedBox(width: AppSizes.p8),
                        Flexible(
                          child: Text(
                            context.tr('course_completion_view_certificate'),
                            style: StylesManager.buttonLabel(colors.onSurface),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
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
