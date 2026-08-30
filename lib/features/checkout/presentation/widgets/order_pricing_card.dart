import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';

class OrderPricingCard extends StatelessWidget {
  const OrderPricingCard({
    super.key,
    required this.price,
    this.originalPrice,
    this.priceLabelKey = 'order_summary_course_price',
    this.discountAmount,
    this.showCouponField = false,
    this.couponController,
    this.isApplyingCoupon = false,
    this.couponAppliedLocally = false,
    this.couponError,
    this.onCouponCodeChanged,
    this.onApplyCoupon,
  });

  final String price;
  final String? originalPrice;
  final String priceLabelKey;
  final double? discountAmount;
  final bool showCouponField;
  final TextEditingController? couponController;
  final bool isApplyingCoupon;
  final bool couponAppliedLocally;
  final String? couponError;
  final ValueChanged<String>? onCouponCodeChanged;
  final VoidCallback? onApplyCoupon;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final currency = context.tr('course_details_currency_jod');
    final amount = '$price $currency';
    final hasDiscount = (discountAmount ?? 0) > 0;
    final basePrice = originalPrice ?? price;
    final baseAmount = '$basePrice $currency';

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
            label: context.displayText(priceLabelKey),
            value: hasDiscount ? baseAmount : amount,
            emphasized: false,
          ),
          if (hasDiscount) ...[
            SizedBox(height: AppSizes.h10),
            _PriceRow(
              label: context.tr('order_summary_discount'),
              value: '-${discountAmount!.toStringAsFixed(2)} $currency',
              emphasized: false,
            ),
          ],
          if (showCouponField && couponController != null) ...[
            SizedBox(height: AppSizes.h12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: couponController,
                    onChanged: onCouponCodeChanged,
                    style: StylesManager.languageLabel(colors.onSurface)
                        .copyWith(
                      fontSize: AppSizes.sp13,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: context.tr('order_summary_coupon_hint'),
                      hintStyle: StylesManager.subtitleRegular(colors.subtitle),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: AppSizes.p12,
                        vertical: AppSizes.p10,
                      ),
                      filled: true,
                      fillColor: isDark
                          ? ColorsManager.fieldFillDark
                          : ColorsManager.fieldFill,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppSizes.r12),
                        borderSide: BorderSide(color: colors.tileBorder),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppSizes.r12),
                        borderSide: BorderSide(color: colors.tileBorder),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppSizes.r12),
                        borderSide: const BorderSide(
                          color: ColorsManager.otpActiveBorder,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: AppSizes.p8),
                SizedBox(
                  height: AppSizes.h(42),
                  child: TextButton(
                    onPressed: isApplyingCoupon ? null : onApplyCoupon,
                    style: TextButton.styleFrom(
                      backgroundColor: ColorsManager.otpActiveBorder,
                      foregroundColor: ColorsManager.white,
                      padding: EdgeInsets.symmetric(horizontal: AppSizes.p14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.r12),
                      ),
                    ),
                    child: isApplyingCoupon
                        ? SizedBox(
                            width: AppSizes.w(18),
                            height: AppSizes.w(18),
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              color: ColorsManager.white,
                            ),
                          )
                        : Text(
                            context.tr('order_summary_apply_coupon'),
                            style: StylesManager.languageLabel(
                              ColorsManager.white,
                            ).copyWith(
                              fontSize: AppSizes.sp13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ],
            ),
            if (couponAppliedLocally) ...[
              SizedBox(height: AppSizes.h8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  context.tr('order_summary_coupon_saved_local'),
                  style: StylesManager.subtitleRegular(
                    ColorsManager.otpActiveBorder,
                  ).copyWith(fontSize: AppSizes.sp12),
                ),
              ),
            ],
            if (couponError != null && couponError!.isNotEmpty) ...[
              SizedBox(height: AppSizes.h8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  couponError!,
                  style: StylesManager.subtitleRegular(
                    ColorsManager.error,
                  ).copyWith(fontSize: AppSizes.sp12),
                ),
              ),
            ],
          ],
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
