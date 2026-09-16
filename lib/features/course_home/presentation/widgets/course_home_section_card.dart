import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';
import 'package:elite_academy/features/course_home/domain/entities/course_home_data.dart';
import 'package:elite_academy/features/course_home/presentation/cubits/course_home_cubit.dart';
import 'package:elite_academy/features/assignment/presentation/views/assignment_view.dart';
import 'package:elite_academy/features/lesson_player/domain/entities/lesson_player_nav_target.dart';
import 'package:elite_academy/features/lesson_player/presentation/lesson_player_navigation.dart';
import 'package:elite_academy/features/quiz/presentation/views/quiz_intro_view.dart';

class CourseHomeSectionCard extends StatelessWidget {
  const CourseHomeSectionCard({
    super.key,
    required this.section,
    required this.expanded,
    required this.onToggle,
    this.playlist = const [],
  });

  final CourseHomeSection section;
  final bool expanded;
  final VoidCallback onToggle;
  final List<LessonPlayerNavTarget> playlist;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? colors.surface : ColorsManager.white,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.black.withValues(alpha: 0.05),
            blurRadius: AppSizes.w(10),
            offset: Offset(0, AppSizes.h(2)),
          ),
        ],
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
                  Container(
                    width: AppSizes.w(36),
                    height: AppSizes.w(36),
                    decoration: BoxDecoration(
                      color: isDark
                          ? colors.scaffoldBackground
                          : const Color(0xFFEEF0F3),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: SvgPicture.asset(
                      AssetsManager.videoBadgeIcon,
                      width: AppSizes.sp16,
                      height: AppSizes.sp16,
                      fit: BoxFit.contain,
                      matchTextDirection: false,
                      colorFilter: const ColorFilter.mode(
                        ColorsManager.primary,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                  SizedBox(width: AppSizes.p12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.displayText(section.titleKey),
                          style: StylesManager.languageLabel(colors.onSurface)
                              .copyWith(
                            fontSize: AppSizes.sp13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: AppSizes.h4),
                        Text(
                          context.itemsCountLabel(section.items.length),
                          style: StylesManager.subtitleRegular(colors.subtitle)
                              .copyWith(fontSize: AppSizes.sp11),
                        ),
                      ],
                    ),
                  ),
                  Icon(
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
          if (expanded && section.items.isNotEmpty) ...[
            Divider(height: 1, color: colors.divider.withValues(alpha: 0.7)),
            Padding(
              padding: EdgeInsets.all(AppSizes.p12),
              child: Column(
                children: [
                  for (var i = 0; i < section.items.length; i++) ...[
                    if (i > 0) SizedBox(height: AppSizes.h8),
                    CourseHomeItemRow(
                      item: section.items[i],
                      onTap: section.items[i].state == CourseHomeItemState.locked
                          ? null
                          : switch (section.items[i].type) {
                        CourseHomeItemType.lesson => () async {
                            await openLessonPlayerNavTarget(
                              context,
                              target: LessonPlayerNavTarget(
                                id: section.items[i].id,
                                kind: LessonPlayerNavKind.lesson,
                              ),
                              playlist: playlist,
                              courseId: () {
                                final home =
                                    context.read<CourseHomeCubit>().state;
                                return home is CourseHomeLoaded
                                    ? home.data.courseId
                                    : null;
                              }(),
                              courseTitle: () {
                                final home =
                                    context.read<CourseHomeCubit>().state;
                                return home is CourseHomeLoaded
                                    ? home.data.titleKey
                                    : null;
                              }(),
                            );
                            if (!context.mounted) return;
                            // Refresh backend enrollment % after lesson progress.
                            context.read<CourseHomeCubit>().load();
                          },
                        CourseHomeItemType.quiz => () async {
                            final home = context.read<CourseHomeCubit>().state;
                            final course = home is CourseHomeLoaded
                                ? home.data
                                : null;
                            await Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => QuizIntroView(
                                  quizId: section.items[i].id,
                                  courseId: course?.courseId,
                                  courseTitle: course?.titleKey,
                                ),
                              ),
                            );
                            if (!context.mounted) return;
                            context.read<CourseHomeCubit>().load();
                          },
                        CourseHomeItemType.assignment => () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => AssignmentView(
                                  assignmentId: section.items[i].id,
                                ),
                              ),
                            );
                            if (!context.mounted) return;
                            context.read<CourseHomeCubit>().load();
                          },
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class CourseHomeItemRow extends StatelessWidget {
  const CourseHomeItemRow({
    super.key,
    required this.item,
    this.onTap,
  });

  final CourseHomeItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final isActive = item.state == CourseHomeItemState.active;
    final subtitle = _itemSubtitle(context, item);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.r12),
        child: Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.p12,
        vertical: AppSizes.p10,
      ),
      decoration: BoxDecoration(
        color: isDark ? colors.scaffoldBackground : ColorsManager.white,
        borderRadius: BorderRadius.circular(AppSizes.r12),
        border: Border.all(color: colors.tileBorder.withValues(alpha: 0.8)),
      ),
      child: Row(
        children: [
          _LeadingIcon(item: item),
          SizedBox(width: AppSizes.p10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.displayText(item.titleKey),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: StylesManager.languageLabel(colors.onSurface).copyWith(
                    fontSize: AppSizes.sp12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  SizedBox(height: AppSizes.h4),
                  Text(
                    subtitle,
                    style: StylesManager.subtitleRegular(colors.subtitle)
                        .copyWith(fontSize: AppSizes.sp11),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: AppSizes.p8),
          if (isActive)
            Container(
              width: AppSizes.w(34),
              height: AppSizes.w(34),
              decoration: BoxDecoration(
                color: ColorsManager.primary,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: ColorsManager.primary.withValues(alpha: 0.25),
                    blurRadius: AppSizes.w(8),
                    offset: Offset(0, AppSizes.h(2)),
                  ),
                ],
              ),
              child: AppForwardIcon(
                size: AppSizes.sp16,
                color: ColorsManager.white,
              ),
            )
          else
            AppForwardIcon(
              size: AppSizes.sp16,
              color: colors.subtitle,
            ),
        ],
      ),
        ),
      ),
    );
  }

  String _itemSubtitle(BuildContext context, CourseHomeItem item) {
    final typeLabel = switch (item.type) {
      CourseHomeItemType.quiz => context.tr('course_home_item_quiz'),
      CourseHomeItemType.assignment =>
        context.tr('course_home_item_assignment'),
      CourseHomeItemType.lesson => '',
    };
    final minutes = item.durationMinutes;
    final duration = minutes != null && minutes > 0
        ? context.minutesLabel(minutes)
        : '';
    if (typeLabel.isNotEmpty && duration.isNotEmpty) {
      return '$typeLabel · $duration';
    }
    if (typeLabel.isNotEmpty) return typeLabel;
    if (duration.isNotEmpty) return duration;
    final raw = item.subtitleKey.trim();
    final match = RegExp(r'^(\d+)\s*min$', caseSensitive: false).firstMatch(raw);
    if (match != null) {
      return context.minutesLabel(int.parse(match.group(1)!));
    }
    return context.displayText(raw);
  }
}

class _LeadingIcon extends StatelessWidget {
  const _LeadingIcon({required this.item});

  final CourseHomeItem item;

  @override
  Widget build(BuildContext context) {
    const badge = 28.0;
    const glyph = 14.0;

    if (item.state == CourseHomeItemState.completed) {
      return Container(
        width: AppSizes.w(20),
        height: AppSizes.w(20),
        decoration: const BoxDecoration(
          color: Color(0xFF34C759),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: AppIcon(
          Icons.check_rounded,
          size: AppSizes.sp12,
          color: ColorsManager.white,
        ),
      );
    }

    if (item.type == CourseHomeItemType.quiz) {
      return _IconBadge(
        size: badge,
        background: const Color(0xFFE8F1FF),
        child: SvgPicture.asset(
          AssetsManager.quizChecklistIcon,
          width: glyph,
          height: glyph,
          fit: BoxFit.contain,
          matchTextDirection: false,
        ),
      );
    }

    if (item.type == CourseHomeItemType.assignment) {
      return _IconBadge(
        size: badge,
        background: const Color(0xFFF3EDE4),
        child: SvgPicture.asset(
          AssetsManager.assignmentUploadIcon,
          width: glyph,
          height: glyph,
          fit: BoxFit.contain,
          matchTextDirection: false,
        ),
      );
    }

    return _IconBadge(
      size: badge,
      background: const Color(0xFFEEF0F3),
      child: SvgPicture.asset(
        AssetsManager.videoBadgeIcon,
        width: glyph,
        height: glyph,
        fit: BoxFit.contain,
        matchTextDirection: false,
        colorFilter: const ColorFilter.mode(
          ColorsManager.primary,
          BlendMode.srcIn,
        ),
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({
    required this.size,
    required this.background,
    required this.child,
  });

  final double size;
  final Color background;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
      ),
      child: child,
    );
  }
}
