import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';
import 'package:elite_academy/features/course_details/domain/entities/course_details_data.dart';
import 'package:elite_academy/features/course_details/presentation/views/pdf_viewer_view.dart';

class CourseContentTab extends StatelessWidget {
  const CourseContentTab({
    super.key,
    required this.sections,
    required this.isExpanded,
    required this.onToggle,
  });

  final List<CourseSection> sections;
  final bool Function(String id) isExpanded;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var index = 0; index < sections.length; index++) ...[
          if (index > 0) SizedBox(height: AppSizes.h10),
          _SectionCard(
            index: index + 1,
            section: sections[index],
            expanded: isExpanded(sections[index].id),
            onToggle: () => onToggle(sections[index].id),
          ),
        ],
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.index,
    required this.section,
    required this.expanded,
    required this.onToggle,
  });

  final int index;
  final CourseSection section;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? colors.surface : ColorsManager.white,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        border: Border.all(color: colors.tileBorder.withValues(alpha: 0.8)),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(AppSizes.r16),
            child: Padding(
              padding: EdgeInsets.all(AppSizes.p14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '$index# ${context.tr(section.titleKey)}',
                      style: StylesManager.languageLabel(colors.onSurface)
                          .copyWith(
                        fontSize: AppSizes.sp13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSizes.p10,
                      vertical: AppSizes.p4,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? colors.scaffoldBackground
                          : const Color(0xFFF0F0F0),
                      borderRadius: BorderRadius.circular(AppSizes.rFull),
                    ),
                    child: Text(
                      context.tr(
                        'course_details_lessons_count',
                        args: ['${section.lessonsCount}'],
                      ),
                      style: StylesManager.subtitleRegular(colors.subtitle)
                          .copyWith(fontSize: AppSizes.sp11),
                    ),
                  ),
                  SizedBox(width: AppSizes.p8),
                  AppIcon(
                    expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: AppSizes.sp22,
                    color: colors.subtitle,
                  ),
                ],
              ),
            ),
          ),
          if (expanded && section.lessons.isNotEmpty) ...[
            Divider(height: 1, color: colors.divider.withValues(alpha: 0.6)),
            Padding(
              padding: EdgeInsets.all(AppSizes.p12),
              child: Column(
                children: section.lessons
                    .map(
                      (lesson) => Padding(
                        padding: EdgeInsets.only(bottom: AppSizes.h8),
                        child: _LessonRow(lesson: lesson),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LessonRow extends StatelessWidget {
  const _LessonRow({required this.lesson});

  final CourseLesson lesson;

  static const Color _durationGold = Color(0xFFA68A64);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    // RTL Row: first child = physical right, last = physical left.
    // Video:   right play-circle · title · duration · left play-circle
    // Locked:  right play-circle · title · duration · left lock-circle
    // PDF:     right pdf icon    · title ·           left eye-circle
    final Widget startIcon;
    final Widget endIcon;

    switch (lesson.type) {
      case LessonType.video:
        // Play glyph points right in both RTL and LTR (asset not mirrored).
        startIcon = const _NavyCircleIcon(AssetsManager.playFillIcon);
        endIcon = const _NavyCircleIcon(AssetsManager.playFillIcon);
      case LessonType.locked:
        startIcon = const _NavyCircleIcon(AssetsManager.playFillIcon);
        endIcon = const _NavyCircleIcon(AssetsManager.lockIcon);
      case LessonType.pdf:
        // PDF asset has top-right fold; do not mirror in RTL.
        startIcon = AppAssetIcon(
          AssetsManager.pdfIcon,
          size: AppSizes.sp22,
        );
        endIcon = const _NavyCircleIcon(AssetsManager.eyeIcon);
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: lesson.type == LessonType.pdf
            ? () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PdfViewerView(
                      fileNameKey: lesson.titleKey,
                    ),
                  ),
                );
              }
            : null,
        borderRadius: BorderRadius.circular(AppSizes.r12),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppSizes.p10,
            vertical: AppSizes.p10,
          ),
          decoration: BoxDecoration(
            color:
                isDark ? colors.scaffoldBackground : const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(AppSizes.r12),
          ),
          child: Row(
            children: [
              startIcon,
              SizedBox(width: AppSizes.p10),
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        context.tr(lesson.titleKey),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: StylesManager.languageLabel(colors.onSurface)
                            .copyWith(
                          fontSize: AppSizes.sp12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (lesson.durationKey != null) ...[
                      SizedBox(width: AppSizes.p8),
                      Text(
                        context.tr(lesson.durationKey!),
                        style: StylesManager.subtitleRegular(_durationGold)
                            .copyWith(
                          fontSize: AppSizes.sp11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: AppSizes.p8),
              endIcon,
            ],
          ),
        ),
      ),
    );
  }
}

class _NavyCircleIcon extends StatelessWidget {
  const _NavyCircleIcon(this.asset);

  final String asset;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.w(28),
      height: AppSizes.w(28),
      decoration: const BoxDecoration(
        color: ColorsManager.primary,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      // Keep glyph orientation fixed (e.g. play triangle always points right).
      child: AppAssetIcon(
        asset,
        size: AppSizes.sp14,
        color: ColorsManager.white,
      ),
    );
  }
}
