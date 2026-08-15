import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/features/lesson_player/domain/entities/lesson_player_data.dart';

class LessonPlayerTabs extends StatelessWidget {
  const LessonPlayerTabs({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final LessonPlayerTab selected;
  final ValueChanged<LessonPlayerTab> onChanged;

  static const _tabs = LessonPlayerTab.values;

  String _label(LessonPlayerTab tab) {
    switch (tab) {
      case LessonPlayerTab.about:
        return 'lesson_player_tab_about';
      case LessonPlayerTab.attachments:
        return 'lesson_player_tab_attachments';
      case LessonPlayerTab.notes:
        return 'lesson_player_tab_notes';
      case LessonPlayerTab.qa:
        return 'lesson_player_tab_qa';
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
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _tabs.map((tab) {
            final isSelected = tab == selected;
            return Padding(
              padding: EdgeInsetsDirectional.only(end: AppSizes.p4),
              child: Material(
                color: isSelected
                    ? ColorsManager.otpActiveBorder
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(AppSizes.rFull),
                child: InkWell(
                  onTap: () => onChanged(tab),
                  borderRadius: BorderRadius.circular(AppSizes.rFull),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSizes.p14,
                      vertical: AppSizes.p10,
                    ),
                    child: Text(
                      context.tr(_label(tab)),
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
      ),
    );
  }
}
