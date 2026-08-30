import 'dart:math' as math;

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
import 'package:elite_academy/features/lesson_player/domain/entities/lesson_player_data.dart';

class LessonStatsCard extends StatelessWidget {
  const LessonStatsCard({super.key, required this.data});

  final LessonPlayerData data;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final percent = (data.progress * 100).round();

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.p8,
        vertical: AppSizes.p12,
      ),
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
      // RTL: lesson → duration → progress maps to right → middle → left.
      child: Row(
        children: [
          Expanded(
            child: _StatCell(
              label: context.tr('lesson_player_lesson_number'),
              value: '${data.lessonNumber}',
              icon: _MiniCircle(
                child: AppAssetIcon(
                  AssetsManager.videoBadgeIcon,
                  size: AppSizes.sp12,
                  color: ColorsManager.primary,
                ),
              ),
            ),
          ),
          Container(width: 1, height: AppSizes.h(36), color: colors.divider),
          Expanded(
            child: _StatCell(
              label: context.tr('lesson_player_duration'),
              value: context.displayText(data.durationLabelKey),
              icon: _MiniCircle(
                child: AppIcon(
                  Icons.hourglass_bottom_rounded,
                  size: AppSizes.sp12,
                  color: ColorsManager.primary,
                ),
              ),
            ),
          ),
          Container(width: 1, height: AppSizes.h(36), color: colors.divider),
          Expanded(
            child: _StatCell(
              label: context.tr('lesson_player_progress'),
              value: '$percent%',
              icon: SizedBox(
                width: AppSizes.w(22),
                height: AppSizes.w(22),
                child: CustomPaint(
                  painter: _MiniRingPainter(
                    progress: data.progress,
                    color: ColorsManager.primary,
                    track: colors.divider,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    // Icon on the start side (right in RTL, left in LTR); text beside it.
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSizes.p4),
      child: Row(
        children: [
          icon,
          SizedBox(width: AppSizes.p6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: StylesManager.subtitleRegular(colors.subtitle)
                      .copyWith(fontSize: AppSizes.sp10),
                ),
                SizedBox(height: AppSizes.h4),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: StylesManager.languageLabel(colors.onSurface).copyWith(
                    fontSize: AppSizes.sp13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniCircle extends StatelessWidget {
  const _MiniCircle({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    return Container(
      width: AppSizes.w(20),
      height: AppSizes.w(20),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isDark
            ? ColorsManager.primary.withValues(alpha: 0.18)
            : const Color(0xFFEEF0F3),
        shape: BoxShape.circle,
      ),
      child: child,
    );
  }
}

class _MiniRingPainter extends CustomPainter {
  _MiniRingPainter({
    required this.progress,
    required this.color,
    required this.track,
  });

  final double progress;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.14;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - stroke) / 2;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    // Clockwise from 12 o'clock — not mirrored for RTL.
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
