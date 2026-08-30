import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/features/course_details/domain/entities/course_details_data.dart';

class CourseAboutTab extends StatelessWidget {
  const CourseAboutTab({super.key, required this.data});

  final CourseDetailsData data;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final about = context.displayText(data.aboutKey).trim();
    final hasAbout = about.isNotEmpty;
    final hasIncludes = data.includes.isNotEmpty;
    final hasLearning = data.learningPoints.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasAbout) ...[
          Text(
            context.tr('course_details_about_heading'),
            style: StylesManager.languageLabel(colors.onSurface).copyWith(
              fontSize: AppSizes.sp15,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: AppSizes.h8),
          Text(
            about,
            style: StylesManager.subtitleRegular(colors.subtitle).copyWith(
              fontSize: AppSizes.sp13,
              height: 1.55,
            ),
          ),
          if (hasIncludes || hasLearning) SizedBox(height: AppSizes.h20),
        ],
        if (hasIncludes) ...[
          Text(
            context.tr('course_details_includes_heading'),
            style: StylesManager.languageLabel(colors.onSurface).copyWith(
              fontSize: AppSizes.sp15,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: AppSizes.h12),
          ...data.includes.map(
            (item) => Padding(
              padding: EdgeInsets.only(bottom: AppSizes.h12),
              child: Row(
                children: [
                  AppAssetIcon(
                    item.iconAsset,
                    size: AppSizes.iconAction,
                    color: ColorsManager.otpActiveBorder,
                  ),
                  SizedBox(width: AppSizes.p12),
                  Expanded(
                    child: Text(
                      context.displayText(
                        item.labelKey,
                        args: item.labelArgs,
                      ),
                      style: StylesManager.subtitleRegular(colors.subtitle)
                          .copyWith(fontSize: AppSizes.sp13),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (hasLearning) SizedBox(height: AppSizes.h8),
        ],
        if (hasLearning) ...[
          Text(
            context.tr('course_details_learn_heading'),
            style: StylesManager.languageLabel(colors.onSurface).copyWith(
              fontSize: AppSizes.sp15,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: AppSizes.h12),
          ...data.learningPoints.map(
            (key) => Padding(
              padding: EdgeInsets.only(bottom: AppSizes.h10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: AppSizes.h6),
                    child: Container(
                      width: AppSizes.w(6),
                      height: AppSizes.w(6),
                      decoration: BoxDecoration(
                        color: colors.subtitle,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  SizedBox(width: AppSizes.p10),
                  Expanded(
                    child: Text(
                      context.displayText(key),
                      style: StylesManager.subtitleRegular(colors.subtitle)
                          .copyWith(fontSize: AppSizes.sp13, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
