import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/secondary_button.dart';
import 'package:elite_academy/core/widgets/sheet_drag_handle.dart';

class OrderConfirmationSheet extends StatelessWidget {
  const OrderConfirmationSheet({
    super.key,
    required this.onGoToOrders,
    required this.onContinueBrowsing,
    this.titleKey = 'order_confirmation_title',
    this.bodyKey = 'order_confirmation_body',
    this.illustrationAsset = AssetsManager.orderSuccessIllustration,
  });

  final VoidCallback onGoToOrders;
  final VoidCallback onContinueBrowsing;
  final String titleKey;
  final String bodyKey;
  final String illustrationAsset;

  static Future<void> show(
    BuildContext context, {
    required VoidCallback onGoToOrders,
    required VoidCallback onContinueBrowsing,
    String titleKey = 'order_confirmation_title',
    String bodyKey = 'order_confirmation_body',
    String illustrationAsset = AssetsManager.orderSuccessIllustration,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: ColorsManager.transparent,
      builder: (_) => OrderConfirmationSheet(
        onGoToOrders: onGoToOrders,
        onContinueBrowsing: onContinueBrowsing,
        titleKey: titleKey,
        bodyKey: bodyKey,
        illustrationAsset: illustrationAsset,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      width: double.infinity,
      padding: EdgeInsetsDirectional.only(
        start: AppSizes.p20,
        end: AppSizes.p20,
        top: AppSizes.p12,
        bottom: AppSizes.h24,
      ),
      decoration: BoxDecoration(
        color: colors.sheet,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.r32)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetDragHandle(),
            SizedBox(height: AppSizes.h24),
            Image.asset(
              illustrationAsset,
              height: AppSizes.h(140),
              fit: BoxFit.contain,
              matchTextDirection: false,
            ),
            SizedBox(height: AppSizes.h20),
            Text(
              context.displayText(titleKey),
              textAlign: TextAlign.center,
              style: StylesManager.titleBold(colors.onSurface).copyWith(
                fontSize: AppSizes.sp18,
              ),
            ),
            SizedBox(height: AppSizes.h12),
            Text(
              context.displayText(bodyKey),
              textAlign: TextAlign.center,
              style: StylesManager.subtitleRegular(colors.subtitle).copyWith(
                fontSize: AppSizes.sp13,
                height: 1.5,
              ),
            ),
            SizedBox(height: AppSizes.h28),
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: context.tr('order_confirmation_go_orders'),
                    height: AppSizes.h40,
                    onPressed: onGoToOrders,
                  ),
                ),
                SizedBox(width: AppSizes.p10),
                Expanded(
                  child: SecondaryButton(
                    label: context.tr('order_confirmation_continue'),
                    height: AppSizes.h40,
                    onPressed: onContinueBrowsing,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
