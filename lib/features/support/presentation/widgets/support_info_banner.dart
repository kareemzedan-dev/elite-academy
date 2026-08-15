import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';

class SupportInfoBanner extends StatelessWidget {
  const SupportInfoBanner({
    super.key,
    required this.text,
    required this.illustrationAsset,
    this.illustrationAtStart = false,
    this.subtitle,
  });

  final String text;
  final String? subtitle;
  final String illustrationAsset;

  /// When true, illustration follows ambient start (right in RTL).
  /// Default false matches design: illustration on visual left.
  final bool illustrationAtStart;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final ambientDirection = Directionality.of(context);

    final illustration = Image.asset(
      illustrationAsset,
      width: AppSizes.w(96),
      height: AppSizes.w(96),
      fit: BoxFit.contain,
      matchTextDirection: false,
    );

    final copy = Expanded(
      child: Directionality(
        textDirection: ambientDirection,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              text,
              textAlign: TextAlign.start,
              style: StylesManager.languageLabel(ColorsManager.white).copyWith(
                fontSize: AppSizes.sp14,
                height: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (subtitle != null) ...[
              SizedBox(height: AppSizes.h6),
              Text(
                subtitle!,
                textAlign: TextAlign.start,
                style: StylesManager.subtitleRegular(
                  ColorsManager.white.withValues(alpha: 0.85),
                ).copyWith(fontSize: AppSizes.sp12, height: 1.4),
              ),
            ],
          ],
        ),
      ),
    );

    final rowChildren = illustrationAtStart
        ? <Widget>[
            illustration,
            SizedBox(width: AppSizes.p12),
            copy,
          ]
        : <Widget>[
            // Visual left: illustration, visual right: text.
            illustration,
            SizedBox(width: AppSizes.p14),
            copy,
          ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSizes.p14),
      decoration: BoxDecoration(
        color: colors.buttonBackground,
        borderRadius: BorderRadius.circular(AppSizes.r24),
      ),
      child: Directionality(
        textDirection:
            illustrationAtStart ? ambientDirection : TextDirection.ltr,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: rowChildren,
        ),
      ),
    );
  }
}
