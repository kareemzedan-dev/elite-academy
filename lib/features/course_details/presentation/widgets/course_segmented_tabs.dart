import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/features/course_details/domain/entities/course_details_data.dart';

class CourseSegmentedTabs extends StatelessWidget {
  const CourseSegmentedTabs({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final CourseDetailsTab selected;
  final ValueChanged<CourseDetailsTab> onChanged;

  static const _tabs = CourseDetailsTab.values;

  String _label(CourseDetailsTab tab) {
    switch (tab) {
      case CourseDetailsTab.about:
        return 'course_details_tab_about';
      case CourseDetailsTab.content:
        return 'course_details_tab_content';
      case CourseDetailsTab.reviews:
        return 'course_details_tab_reviews';
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Container(
      padding: EdgeInsets.all(AppSizes.p4),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : const Color(0xFFF3F3F3),
        borderRadius: BorderRadius.circular(AppSizes.rFull),
        border: Border.all(color: colors.tileBorder.withValues(alpha: 0.7)),
      ),
      child: Row(
        children: _tabs.map((tab) {
          final isSelected = tab == selected;
          return Expanded(
            child: Material(
              color: isSelected
                  ? ColorsManager.otpActiveBorder
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(AppSizes.rFull),
              child: InkWell(
                onTap: () => onChanged(tab),
                borderRadius: BorderRadius.circular(AppSizes.rFull),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSizes.p10),
                  child: Text(
                    context.tr(_label(tab)),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: StylesManager.subtitleRegular(
                      isSelected ? ColorsManager.white : colors.onSurface,
                    ).copyWith(
                      fontSize: AppSizes.sp12,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
