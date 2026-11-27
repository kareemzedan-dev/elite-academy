import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/dashed_border.dart';

/// Dashed upload zone reused by receipt / assignment flows.
class AppUploadZone extends StatelessWidget {
  const AppUploadZone({
    super.key,
    required this.onTap,
    required this.hintTitleKey,
    required this.hintActionKey,
    required this.formatsKey,
    this.preview,
  });

  final VoidCallback onTap;
  final String hintTitleKey;
  final String hintActionKey;
  final String formatsKey;
  final Widget? preview;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Material(
      color: ColorsManager.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        child: DashedBorder(
          color: colors.tileBorder,
          borderRadius: AppSizes.r16,
          padding: EdgeInsets.symmetric(
            horizontal: AppSizes.p16,
            vertical: AppSizes.h28,
          ),
          child: preview ??
              _EmptyHint(
                hintTitleKey: hintTitleKey,
                hintActionKey: hintActionKey,
                formatsKey: formatsKey,
              ),
        ),
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint({
    required this.hintTitleKey,
    required this.hintActionKey,
    required this.formatsKey,
  });

  final String hintTitleKey;
  final String hintActionKey;
  final String formatsKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Column(
      children: [
        AppAssetIcon(
          AssetsManager.uploadIcon,
          size: AppSizes.sp(40),
          color: ColorsManager.primary,
        ),
        SizedBox(height: AppSizes.h14),
        Text.rich(
          TextSpan(
            style: StylesManager.subtitleRegular(colors.onSurface).copyWith(
              fontSize: AppSizes.sp14,
              height: 1.4,
            ),
            children: [
              TextSpan(text: '${context.displayText(hintTitleKey)} '),
              TextSpan(
                text: context.displayText(hintActionKey),
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: colors.onSurface,
                ),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: AppSizes.h8),
        Text(
          context.displayText(formatsKey),
          textAlign: TextAlign.center,
          style: StylesManager.subtitleRegular(colors.subtitle)
              .copyWith(fontSize: AppSizes.sp12, height: 1.35),
        ),
      ],
    );
  }
}
