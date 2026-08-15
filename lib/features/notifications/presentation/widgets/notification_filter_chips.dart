import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/features/notifications/domain/entities/notification_category.dart';

class NotificationFilterChips extends StatelessWidget {
  const NotificationFilterChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final NotificationCategory selected;
  final ValueChanged<NotificationCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    // Keep design order: All → Orders → Offers → Wallet (start → end).
    const filters = NotificationCategory.values;

    return SizedBox(
      height: AppSizes.h(40),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsetsDirectional.symmetric(horizontal: AppSizes.p16),
        itemCount: filters.length,
        separatorBuilder: (context, index) => SizedBox(width: AppSizes.p8),
        itemBuilder: (context, index) {
          final category = filters[index];
          final isSelected = category == selected;
          return _FilterChip(
            label: context.tr(category.labelKey),
            isSelected: isSelected,
            onTap: () => onSelected(category),
          );
        },
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Material(
      color: isSelected
          ? ColorsManager.otpActiveBorder
          : (context.isDarkMode ? colors.surface : ColorsManager.white),
      borderRadius: BorderRadius.circular(AppSizes.rFull),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.rFull),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppSizes.p16,
            vertical: AppSizes.p8,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSizes.rFull),
            border: isSelected ? null : Border.all(color: colors.tileBorder),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: StylesManager.subtitleRegular(
              isSelected ? ColorsManager.white : colors.subtitle,
            ).copyWith(
              fontSize: AppSizes.sp13,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
