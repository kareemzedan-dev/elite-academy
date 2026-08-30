import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/app_remote_image.dart';
import 'package:elite_academy/features/services/domain/entities/service_item.dart';

/// Compact service summary used on request forms and order summary.
class ServiceSummaryCard extends StatelessWidget {
  const ServiceSummaryCard({super.key, required this.service});

  final ServiceItem service;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Container(
      padding: EdgeInsets.all(AppSizes.p12),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : ColorsManager.white,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        border: Border.all(color: colors.tileBorder),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.r12),
            child: AppRemoteImage(
              src: service.imageAsset,
              width: AppSizes.w(72),
              height: AppSizes.w(72),
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(width: AppSizes.p12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('service_label'),
                  style: StylesManager.subtitleRegular(
                    ColorsManager.otpActiveBorder,
                  ).copyWith(fontSize: AppSizes.sp12),
                ),
                SizedBox(height: AppSizes.h6),
                Text(
                  context.displayText(service.titleKey),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: StylesManager.languageLabel(colors.onSurface).copyWith(
                    fontSize: AppSizes.sp14,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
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

class ServiceInfoBox extends StatelessWidget {
  const ServiceInfoBox({super.key, required this.textKey});

  final String textKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSizes.p14),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : ColorsManager.lightGray,
        borderRadius: BorderRadius.circular(AppSizes.r16),
      ),
      child: Text(
        context.displayText(textKey),
        textAlign: TextAlign.center,
        style: StylesManager.subtitleRegular(colors.onSurface).copyWith(
          fontSize: AppSizes.sp13,
          height: 1.5,
        ),
      ),
    );
  }
}

class ServiceDetailsTable extends StatelessWidget {
  const ServiceDetailsTable({super.key, required this.rows});

  final List<ServiceDetailRow> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.p16,
        vertical: AppSizes.h4,
      ),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : ColorsManager.white,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        border: Border.all(color: colors.tileBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const _DashedRowDivider(),
            Padding(
              padding: EdgeInsets.symmetric(vertical: AppSizes.h14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.displayText(rows[i].labelKey),
                    style: StylesManager.subtitleRegular(colors.onSurface)
                        .copyWith(
                      fontSize: AppSizes.sp13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(width: AppSizes.p12),
                  Expanded(
                    child: Text(
                      context.displayText(rows[i].valueKey),
                      textAlign: TextAlign.end,
                      style: StylesManager.languageLabel(colors.onSurface)
                          .copyWith(
                        fontSize: AppSizes.sp13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DashedRowDivider extends StatelessWidget {
  const _DashedRowDivider();

  @override
  Widget build(BuildContext context) {
    final color = context.appColors.divider.withValues(alpha: 0.7);
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = (constraints.maxWidth / AppSizes.w(8)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            count,
            (_) => Container(
              width: AppSizes.w(4),
              height: AppSizes.h(1.5),
              color: color,
            ),
          ),
        );
      },
    );
  }
}

class ServicePriceFooter extends StatelessWidget {
  const ServicePriceFooter({
    super.key,
    required this.price,
    required this.buttonLabel,
    required this.onPressed,
  });

  final String price;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Container(
      padding: EdgeInsetsDirectional.only(
        start: AppSizes.p16,
        end: AppSizes.p16,
        top: AppSizes.h12,
        bottom: AppSizes.h12,
      ),
      decoration: BoxDecoration(
        color: isDark ? colors.sheet : ColorsManager.white,
        boxShadow: [
          BoxShadow(
            color: ColorsManager.black.withValues(alpha: 0.06),
            blurRadius: AppSizes.w(14),
            offset: Offset(0, -AppSizes.h(3)),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.tr('service_starts_from'),
                    style: StylesManager.subtitleRegular(colors.subtitle)
                        .copyWith(fontSize: AppSizes.sp12),
                  ),
                  SizedBox(height: AppSizes.h4),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: price,
                          style: StylesManager.languageLabel(
                            ColorsManager.otpActiveBorder,
                          ).copyWith(
                            fontSize: AppSizes.sp18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        TextSpan(
                          text: ' ${context.tr('course_details_currency_jod')}',
                          style: StylesManager.subtitleRegular(colors.subtitle)
                              .copyWith(
                            fontSize: AppSizes.sp12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: AppSizes.w(1),
              height: AppSizes.h40,
              color: colors.divider,
              margin: EdgeInsets.symmetric(horizontal: AppSizes.p12),
            ),
            Expanded(
              flex: 3,
              child: SizedBox(
                height: AppSizes.h56,
                child: ElevatedButton(
                  onPressed: onPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.buttonBackground,
                    foregroundColor: colors.buttonForeground,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSizes.rFull),
                    ),
                  ),
                  child: Text(
                    buttonLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: StylesManager.buttonLabel(colors.buttonForeground),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ServiceFormSectionHeader extends StatelessWidget {
  const ServiceFormSectionHeader({
    super.key,
    required this.labelKey,
    this.iconAsset,
    this.iconSize,
  });

  final String labelKey;
  final String? iconAsset;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final resolvedIconSize = iconSize ?? AppSizes.sp20;

    return Row(
      children: [
        if (iconAsset != null) ...[
          AppAssetIcon(
            iconAsset!,
            size: resolvedIconSize,
            color: ColorsManager.otpActiveBorder,
          ),
          SizedBox(width: AppSizes.p10),
        ] else ...[
          Container(
            width: AppSizes.w(8),
            height: AppSizes.w(8),
            decoration: const BoxDecoration(
              color: ColorsManager.otpActiveBorder,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: AppSizes.p8),
        ],
        Expanded(
          child: Text(
            context.displayText(labelKey),
            style: StylesManager.languageLabel(colors.onSurface).copyWith(
              fontSize: AppSizes.sp15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
