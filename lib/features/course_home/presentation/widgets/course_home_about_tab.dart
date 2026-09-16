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
import 'package:elite_academy/features/course_home/domain/entities/course_home_data.dart';

class CourseHomeAboutTab extends StatelessWidget {
  const CourseHomeAboutTab({
    super.key,
    required this.data,
    required this.userRating,
    required this.onEditRating,
  });

  final CourseHomeData data;
  final double userRating;
  final VoidCallback onEditRating;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.displayText(data.aboutKey),
          style: StylesManager.subtitleRegular(colors.onSurface).copyWith(
            fontSize: AppSizes.sp13,
            height: 1.55,
          ),
        ),
        SizedBox(height: AppSizes.h16),
        Row(
          children: [
            for (var i = 0; i < data.stats.length; i++) ...[
              if (i > 0) SizedBox(width: AppSizes.p8),
              Expanded(child: _StatCard(stat: data.stats[i])),
            ],
          ],
        ),
        SizedBox(height: AppSizes.h16),
        _RatingCard(
          userRating: userRating,
          onTap: onEditRating,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.stat});

  final CourseHomeStat stat;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final style = _statStyle(stat.kind);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.p10,
        vertical: AppSizes.p12,
      ),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : ColorsManager.white,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.black.withValues(alpha: 0.05),
            blurRadius: AppSizes.w(8),
            offset: Offset(0, AppSizes.h(2)),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: AppSizes.w(36),
            height: AppSizes.w(36),
            decoration: BoxDecoration(
              color: style.background,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: style.child,
          ),
          SizedBox(height: AppSizes.h8),
          Text(
            context.displayText(stat.labelKey),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: StylesManager.subtitleRegular(colors.subtitle)
                .copyWith(fontSize: AppSizes.sp10),
          ),
          SizedBox(height: AppSizes.h6),
          Text(
            stat.kind == CourseHomeStatKind.timeSpent
                ? context.minutesLabel(int.tryParse(stat.valueKey) ?? 0)
                : context.displayText(stat.valueKey),
            textAlign: TextAlign.center,
            style: StylesManager.languageLabel(colors.onSurface).copyWith(
              fontSize: AppSizes.sp13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  _StatVisual _statStyle(CourseHomeStatKind kind) {
    switch (kind) {
      case CourseHomeStatKind.completedLessons:
        return _StatVisual(
          background: ColorsManager.success.withValues(alpha: 0.15),
          child: AppIcon(
            Icons.check_circle_rounded,
            size: AppSizes.sp20,
            color: ColorsManager.success,
          ),
        );
      case CourseHomeStatKind.timeSpent:
        return _StatVisual(
          background: const Color(0xFFFFF0E0),
          child: AppIcon(
            Icons.hourglass_bottom_rounded,
            size: AppSizes.sp18,
            color: const Color(0xFFE89A2E),
          ),
        );
      case CourseHomeStatKind.lastActivity:
        return _StatVisual(
          background: const Color(0xFFFFE8E8),
          child: AppAssetIcon(
            AssetsManager.clockIcon,
            size: AppSizes.sp16,
            color: ColorsManager.error,
          ),
        );
    }
  }
}

class _StatVisual {
  const _StatVisual({required this.background, required this.child});

  final Color background;
  final Widget child;
}

class _RatingCard extends StatelessWidget {
  const _RatingCard({
    required this.userRating,
    required this.onTap,
  });

  final double userRating;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Material(
      color: isDark ? colors.surface : ColorsManager.white,
      borderRadius: BorderRadius.circular(AppSizes.r16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        child: Container(
          padding: EdgeInsets.all(AppSizes.p14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSizes.r16),
            border: Border.all(color: colors.tileBorder),
          ),
          child: Row(
            children: [
              Container(
                width: AppSizes.w(44),
                height: AppSizes.w(44),
                decoration: BoxDecoration(
                  color: ColorsManager.otpActiveFill,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: AppAssetIcon(
                  AssetsManager.starIcon,
                  size: AppSizes.sp20,
                  color: ColorsManager.otpActiveBorder,
                ),
              ),
              SizedBox(width: AppSizes.p12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('course_home_edit_rating'),
                      style: StylesManager.languageLabel(colors.onSurface)
                          .copyWith(
                        fontSize: AppSizes.sp14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: AppSizes.h4),
                    Text(
                      context.tr(
                        'course_home_your_rating',
                        args: [userRating.toStringAsFixed(1)],
                      ),
                      style: StylesManager.subtitleRegular(colors.subtitle)
                          .copyWith(fontSize: AppSizes.sp12),
                    ),
                  ],
                ),
              ),
              AppForwardIcon(
                size: AppSizes.sp18,
                color: colors.onSurface,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
