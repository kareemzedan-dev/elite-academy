import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/features/course_home/domain/entities/course_home_data.dart';

class CourseHomeSegmentedTabs extends StatelessWidget {
  const CourseHomeSegmentedTabs({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final CourseHomeTab selected;
  final ValueChanged<CourseHomeTab> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    const tabs = CourseHomeTab.values;

    return Container(
      padding: EdgeInsets.all(AppSizes.p4),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : const Color(0xFFF3F3F3),
        borderRadius: BorderRadius.circular(AppSizes.rFull),
      ),
      child: Row(
        children: tabs.map((tab) {
          final isSelected = tab == selected;
          final label = tab == CourseHomeTab.content
              ? 'course_home_tab_content'
              : 'course_home_tab_about';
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
                    context.tr(label),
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
