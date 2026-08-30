import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/user_avatar.dart';
import 'package:elite_academy/features/course_details/domain/entities/course_details_data.dart';

class CourseReviewsTab extends StatelessWidget {
  const CourseReviewsTab({super.key, required this.data});

  final CourseDetailsData data;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        RatingSummaryCard(
          average: data.averageRating,
          total: data.totalReviews,
          breakdown: data.ratingBreakdown,
        ),
        SizedBox(height: AppSizes.h14),
        ...data.reviews.map(
          (review) => Padding(
            padding: EdgeInsets.only(bottom: AppSizes.h12),
            child: ReviewCard(review: review),
          ),
        ),
      ],
    );
  }
}

class RatingSummaryCard extends StatelessWidget {
  const RatingSummaryCard({
    super.key,
    required this.average,
    required this.total,
    required this.breakdown,
  });

  final double average;
  final int total;
  final Map<int, int> breakdown;

  static const Color _barOrange = Color(0xFFE8A05A);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final maxCount = breakdown.values.fold<int>(0, (a, b) => a > b ? a : b);

    return Container(
      padding: EdgeInsets.all(AppSizes.p16),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : ColorsManager.white,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        border: Border.all(color: colors.tileBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Text(
                average.toStringAsFixed(1),
                style: StylesManager.titleBold(colors.onSurface).copyWith(
                  fontSize: AppSizes.sp28,
                ),
              ),
              SizedBox(height: AppSizes.h4),
              Row(
                children: List.generate(
                  5,
                  (i) => Padding(
                    padding: EdgeInsetsDirectional.only(end: AppSizes.w(2)),
                    child: AppAssetIcon(
                      AssetsManager.starIcon,
                      size: AppSizes.sp12,
                      color: ColorsManager.accent,
                    ),
                  ),
                ),
              ),
              SizedBox(height: AppSizes.h6),
              Text(
                context.tr(
                  'course_details_ratings_count',
                  args: ['$total'],
                ),
                style: StylesManager.subtitleRegular(colors.subtitle)
                    .copyWith(fontSize: AppSizes.sp11),
              ),
            ],
          ),
          SizedBox(width: AppSizes.p16),
          Expanded(
            child: Column(
              children: List.generate(5, (i) {
                final star = 5 - i;
                final count = breakdown[star] ?? 0;
                final ratio = maxCount == 0 ? 0.0 : count / maxCount;
                return Padding(
                  padding: EdgeInsets.only(bottom: AppSizes.h6),
                  child: Row(
                    children: [
                      Text(
                        '$star',
                        style: StylesManager.subtitleRegular(colors.subtitle)
                            .copyWith(fontSize: AppSizes.sp11),
                      ),
                      SizedBox(width: AppSizes.p8),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AppSizes.rFull),
                          child: SizedBox(
                            height: AppSizes.h(8),
                            child: ColoredBox(
                              color: isDark
                                  ? colors.scaffoldBackground
                                  : const Color(0xFFECECEC),
                              // Fill from start (right in RTL, left in LTR).
                              child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: FractionallySizedBox(
                                  widthFactor: ratio.clamp(0.0, 1.0),
                                  child: const ColoredBox(color: _barOrange),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: AppSizes.p8),
                      SizedBox(
                        width: AppSizes.w(28),
                        child: Text(
                          '$count',
                          textAlign: TextAlign.end,
                          style: StylesManager.subtitleRegular(colors.subtitle)
                              .copyWith(fontSize: AppSizes.sp11),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class ReviewCard extends StatelessWidget {
  const ReviewCard({super.key, required this.review});

  final CourseReview review;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Container(
      padding: EdgeInsets.all(AppSizes.p14),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : ColorsManager.white,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        border: Border.all(color: colors.tileBorder.withValues(alpha: 0.8)),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.black.withValues(alpha: 0.04),
            blurRadius: AppSizes.w(8),
            offset: Offset(0, AppSizes.h(2)),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              UserAvatar(
                name: context.displayText(review.nameKey),
                imageUrl: review.avatarUrl,
                size: AppSizes.w(36),
              ),
              SizedBox(width: AppSizes.p10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.displayText(review.nameKey),
                      style: StylesManager.languageLabel(colors.onSurface)
                          .copyWith(
                        fontSize: AppSizes.sp13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: AppSizes.h4),
                    Row(
                      children: [
                        AppAssetIcon(
                          AssetsManager.clockIcon,
                          size: AppSizes.sp12,
                          color: colors.subtitle,
                        ),
                        SizedBox(width: AppSizes.p4),
                        Flexible(
                          child: Text(
                            context.displayText(review.dateKey),
                            style: StylesManager.subtitleRegular(
                              colors.subtitle,
                            ).copyWith(fontSize: AppSizes.sp11),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Row(
                children: List.generate(
                  5,
                  (i) => Padding(
                    padding: EdgeInsetsDirectional.only(start: AppSizes.w(2)),
                    child: AppAssetIcon(
                      AssetsManager.starIcon,
                      size: AppSizes.sp11,
                      color: i < review.rating.round()
                          ? ColorsManager.accent
                          : colors.subtitle.withValues(alpha: 0.35),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSizes.h12),
          Text(
            context.displayText(review.bodyKey),
            style: StylesManager.subtitleRegular(colors.subtitle).copyWith(
              fontSize: AppSizes.sp13,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
