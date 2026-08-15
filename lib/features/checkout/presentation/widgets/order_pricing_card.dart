import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';

class OrderPricingCard extends StatelessWidget {
  const OrderPricingCard({
    super.key,
    required this.price,
    this.priceLabelKey = 'order_summary_course_price',
  });

  final String price;
  final String priceLabelKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final amount = '$price ${context.tr('course_details_currency_jod')}';

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.p16,
        vertical: AppSizes.p14,
      ),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : ColorsManager.white,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        border: Border.all(color: colors.tileBorder.withValues(alpha: 0.9)),
      ),
      child: Column(
        children: [
          _PriceRow(
            label: context.tr(priceLabelKey),
            value: amount,
            emphasized: false,
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: AppSizes.h12),
            child: const _DottedDivider(),
          ),
          _PriceRow(
            label: context.tr('order_summary_total'),
            value: amount,
            emphasized: true,
          ),
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.label,
    required this.value,
    required this.emphasized,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final style = emphasized
        ? StylesManager.languageLabel(ColorsManager.otpActiveBorder).copyWith(
            fontSize: AppSizes.sp14,
            fontWeight: FontWeight.w700,
          )
        : StylesManager.subtitleRegular(colors.onSurface).copyWith(
            fontSize: AppSizes.sp13,
            fontWeight: FontWeight.w500,
          );

    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(value, style: style),
      ],
    );
  }
}

class _DottedDivider extends StatelessWidget {
  const _DottedDivider();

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
