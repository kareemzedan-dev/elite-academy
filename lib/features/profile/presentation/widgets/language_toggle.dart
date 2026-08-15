import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/features/language/domain/entities/app_language.dart';
import 'package:elite_academy/features/profile/presentation/widgets/profile_icon_badge.dart';

class LanguageToggle extends StatelessWidget {
  const LanguageToggle({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final AppLanguage selected;
  final ValueChanged<AppLanguage> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.p12,
        vertical: AppSizes.p10,
      ),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : ColorsManager.white,
        borderRadius: BorderRadius.circular(AppSizes.rFull),
        border: Border.all(color: colors.tileBorder, width: AppSizes.w(1)),
      ),
      child: Row(
        children: [
          ProfileIconBadge(
            asset: AssetsManager.languageSolidIcon,
            size: AppSizes.w(44),
            iconSize: AppSizes.sp22,
            iconColor: colors.onSurface,
          ),
          SizedBox(width: AppSizes.p10),
          Expanded(
            child: Text(
              'profile_app_language'.tr(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: StylesManager.languageLabel(colors.onSurface).copyWith(
                fontSize: AppSizes.sp14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(width: AppSizes.p8),
          Container(
            padding: EdgeInsets.all(AppSizes.w(3)),
            decoration: BoxDecoration(
              color: isDark
                  ? colors.tileSelectedBackground
                  : ColorsManager.lightGray,
              borderRadius: BorderRadius.circular(AppSizes.rFull),
            ),
            child: Directionality(
              textDirection: ui.TextDirection.ltr,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _LangChip(
                    language: AppLanguage.english,
                    selected: selected == AppLanguage.english,
                    flagAsset: AssetsManager.flagEnglish,
                    labelKey: 'profile_lang_en',
                    onTap: onChanged,
                  ),
                  SizedBox(width: AppSizes.w(2)),
                  _LangChip(
                    language: AppLanguage.arabic,
                    selected: selected == AppLanguage.arabic,
                    flagAsset: AssetsManager.flagArabic,
                    labelKey: 'profile_lang_ar',
                    onTap: onChanged,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LangChip extends StatelessWidget {
  const _LangChip({
    required this.language,
    required this.selected,
    required this.flagAsset,
    required this.labelKey,
    required this.onTap,
  });

  final AppLanguage language;
  final bool selected;
  final String flagAsset;
  final String labelKey;
  final ValueChanged<AppLanguage> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return GestureDetector(
      onTap: () => onTap(language),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(
          horizontal: AppSizes.p8,
          vertical: AppSizes.w(5),
        ),
        decoration: BoxDecoration(
          color: selected
              ? (isDark ? colors.surface : ColorsManager.white)
              : ColorsManager.transparent,
          borderRadius: BorderRadius.circular(AppSizes.rFull),
          border: selected
              ? Border.all(
                  color: colors.buttonBackground,
                  width: AppSizes.w(1.2),
                )
              : Border.all(color: ColorsManager.transparent),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipOval(
              child: SvgPicture.asset(
                flagAsset,
                width: AppSizes.w(14),
                height: AppSizes.w(14),
                fit: BoxFit.cover,
                matchTextDirection: false,
              ),
            ),
            SizedBox(width: AppSizes.p4),
            Text(
              labelKey.tr(),
              style: StylesManager.languageLabel(
                selected ? colors.onSurface : colors.subtitle,
              ).copyWith(
                fontSize: AppSizes.sp11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
