import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/secondary_button.dart';
import 'package:elite_academy/core/widgets/sheet_drag_handle.dart';

/// Professional confirm sheet for rejecting a service price offer.
class OrderRejectOfferSheet extends StatelessWidget {
  const OrderRejectOfferSheet({super.key});

  static Future<bool?> show(BuildContext context) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: ColorsManager.transparent,
      builder: (_) => const OrderRejectOfferSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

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
            Container(
              width: AppSizes.w(72),
              height: AppSizes.w(72),
              decoration: BoxDecoration(
                color: isDark
                    ? ColorsManager.error.withValues(alpha: 0.18)
                    : ColorsManager.error.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Container(
                width: AppSizes.w(48),
                height: AppSizes.w(48),
                decoration: BoxDecoration(
                  color: isDark
                      ? ColorsManager.error.withValues(alpha: 0.28)
                      : ColorsManager.error.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.close_rounded,
                  size: AppSizes.sp28,
                  color: ColorsManager.error,
                ),
              ),
            ),
            SizedBox(height: AppSizes.h20),
            Text(
              context.tr('orders_reject_confirm_title'),
              textAlign: TextAlign.center,
              style: StylesManager.titleBold(colors.onSurface).copyWith(
                fontSize: AppSizes.sp18,
              ),
            ),
            SizedBox(height: AppSizes.h10),
            Text(
              context.tr('orders_reject_confirm_body'),
              textAlign: TextAlign.center,
              style: StylesManager.subtitleRegular(colors.subtitle).copyWith(
                fontSize: AppSizes.sp13,
                height: 1.55,
              ),
            ),
            SizedBox(height: AppSizes.h28),
            // Safe action first (RTL start/right), destructive second.
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: context.tr('profile_go_back'),
                    height: AppSizes.h48,
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ),
                SizedBox(width: AppSizes.p10),
                Expanded(
                  child: SecondaryButton(
                    height: AppSizes.h48,
                    onPressed: () => Navigator.of(context).pop(true),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            context.tr('orders_reject'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: StylesManager.buttonLabel(
                              ColorsManager.error,
                            ).copyWith(fontSize: AppSizes.sp14),
                          ),
                        ),
                        SizedBox(width: AppSizes.p6),
                        Container(
                          width: AppSizes.w(18),
                          height: AppSizes.w(18),
                          decoration: const BoxDecoration(
                            color: ColorsManager.error,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.close_rounded,
                            color: ColorsManager.white,
                            size: AppSizes.sp11,
                          ),
                        ),
                      ],
                    ),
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
