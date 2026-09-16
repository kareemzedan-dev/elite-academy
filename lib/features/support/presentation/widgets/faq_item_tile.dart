import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';
import 'package:elite_academy/features/support/domain/entities/support_models.dart';

class FaqItemTile extends StatelessWidget {
  const FaqItemTile({
    super.key,
    required this.item,
    required this.expanded,
    required this.onTap,
  });

  final FaqItem item;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: expanded
            ? (isDark
                  ? colors.tileSelectedBackground
                  : ColorsManager.otpActiveFill)
            : (isDark ? colors.surface : ColorsManager.white),
        borderRadius: BorderRadius.circular(AppSizes.r16),
        border: Border.all(
          color: expanded ? ColorsManager.transparent : colors.divider,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        child: Padding(
          padding: EdgeInsets.all(AppSizes.p14),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.questionKey.trOrRaw(),
                      style:
                          StylesManager.languageLabel(
                            expanded
                                ? ColorsManager.otpActiveBorder
                                : colors.onSurface,
                          ).copyWith(
                            fontSize: AppSizes.sp14,
                            fontWeight: FontWeight.w700,
                            height: 1.35,
                          ),
                    ),
                  ),
                  SizedBox(width: AppSizes.p8),
                  Container(
                    width: AppSizes.w(28),
                    height: AppSizes.w(28),
                    decoration: BoxDecoration(
                      color: expanded
                          ? ColorsManager.otpActiveFill
                          : colors.buttonBackground,
                      shape: BoxShape.circle,
                    ),
                    child: AppIcon(
                      expanded ? Icons.remove : Icons.add,
                      size: AppSizes.sp16,
                      color: expanded
                          ? ColorsManager.otpActiveBorder
                          : colors.buttonForeground,
                    ),
                  ),
                ],
              ),
              if (expanded) ...[
                SizedBox(height: AppSizes.h12),
                Divider(height: 1, color: colors.divider),
                SizedBox(height: AppSizes.h12),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    item.answerKey.trOrRaw(),
                    style: StylesManager.subtitleRegular(
                      colors.subtitle,
                    ).copyWith(fontSize: AppSizes.sp13, height: 1.55),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
