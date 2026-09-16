import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';

/// Soft pill used on quiz intro (questions / duration / passing score).
class QuizInfoChip extends StatelessWidget {
  const QuizInfoChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.p12,
        vertical: AppSizes.p8,
      ),
      decoration: BoxDecoration(
        color: isDark
            ? ColorsManager.otpActiveBorder.withValues(alpha: 0.18)
            : ColorsManager.otpActiveFill,
        borderRadius: BorderRadius.circular(AppSizes.rFull),
      ),
      child: Text(
        label,
        style: StylesManager.subtitleRegular(ColorsManager.otpActiveBorder)
            .copyWith(
          fontSize: AppSizes.sp12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// RTL-aware progress fill from the start edge (right in Arabic).
class QuizProgressBar extends StatelessWidget {
  const QuizProgressBar({super.key, required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final value = progress.clamp(0.0, 1.0);
    final trackColor =
        isDark ? colors.divider : const Color(0xFFE8E8E8);

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.rFull),
      child: SizedBox(
        width: double.infinity,
        height: AppSizes.h(8),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final fillWidth = constraints.maxWidth * value;
            return Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: trackColor),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: SizedBox(
                    width: fillWidth,
                    height: double.infinity,
                    child: const ColoredBox(color: ColorsManager.primary),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class QuizOptionTile extends StatelessWidget {
  const QuizOptionTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: AppSizes.p14,
            vertical: AppSizes.p14,
          ),
          decoration: BoxDecoration(
            color: isDark ? colors.surface : ColorsManager.white,
            borderRadius: BorderRadius.circular(AppSizes.r16),
            border: Border.all(
              color: selected
                  ? ColorsManager.primary
                  : colors.tileBorder.withValues(alpha: 0.9),
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: StylesManager.languageLabel(colors.onSurface).copyWith(
                    fontSize: AppSizes.sp14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(width: AppSizes.p10),
              Container(
                width: AppSizes.w(22),
                height: AppSizes.w(22),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected
                        ? ColorsManager.primary
                        : colors.subtitle.withValues(alpha: 0.45),
                    width: 1.6,
                  ),
                ),
                alignment: Alignment.center,
                child: selected
                    ? Container(
                        width: AppSizes.w(12),
                        height: AppSizes.w(12),
                        decoration: const BoxDecoration(
                          color: ColorsManager.primary,
                          shape: BoxShape.circle,
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class QuizStatCard extends StatelessWidget {
  const QuizStatCard({
    super.key,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.labelKey,
    required this.value,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String labelKey;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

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
      child: Column(
        children: [
          Container(
            width: AppSizes.w(36),
            height: AppSizes.w(36),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: AppSizes.sp18, color: iconColor),
          ),
          SizedBox(height: AppSizes.h8),
          Text(
            context.tr(labelKey),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: StylesManager.subtitleRegular(colors.subtitle).copyWith(
              fontSize: AppSizes.sp10,
            ),
          ),
          SizedBox(height: AppSizes.h6),
          Text(
            value,
            textAlign: TextAlign.center,
            textDirection: ui.TextDirection.ltr,
            style: StylesManager.languageLabel(colors.onSurface).copyWith(
              fontSize: AppSizes.sp13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
