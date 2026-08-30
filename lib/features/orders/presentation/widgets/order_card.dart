import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/app_remote_image.dart';
import 'package:elite_academy/features/orders/domain/entities/order_item.dart';
import 'package:elite_academy/features/orders/presentation/widgets/order_chips.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.order,
    required this.onDetails,
    this.onAccept,
    this.onReject,
  });

  final OrderItem order;
  final VoidCallback onDetails;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Container(
      padding: EdgeInsets.all(AppSizes.p16),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : ColorsManager.white,
        borderRadius: BorderRadius.circular(AppSizes.r24),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.black.withValues(alpha: 0.06),
            blurRadius: AppSizes.w(16),
            offset: Offset(0, AppSizes.h(4)),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              OrderKindTag(kind: order.kind),
              SizedBox(width: AppSizes.p8),
              OrderDateChip(date: order.date),
              const Spacer(),
              OrderStatusBadge(status: order.status),
            ],
          ),
          SizedBox(height: AppSizes.h16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // RTL start = right: thumbnail on the right, title beside it.
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSizes.r12),
                child: AppRemoteImage(
                  src: order.imageAsset,
                  width: AppSizes.w(64),
                  height: AppSizes.w(64),
                  fit: BoxFit.cover,
                  titleHint: order.titleKey,
                  fallbackSeed: order.courseId ?? order.id,
                ),
              ),
              SizedBox(width: AppSizes.p12),
              Expanded(
                child: Text(
                  context.displayText(order.titleKey),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.start,
                  style: StylesManager.languageLabel(colors.onSurface).copyWith(
                    fontSize: AppSizes.sp15,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          if (order.hasPriceOffer && order.totalPrice != null) ...[
            SizedBox(height: AppSizes.h14),
            Row(
              children: [
                Text(
                  context.tr('orders_total_label'),
                  style: StylesManager.subtitleRegular(colors.subtitle)
                      .copyWith(fontSize: AppSizes.sp13),
                ),
                const Spacer(),
                Text(
                  '${order.totalPrice} ${context.tr('course_details_currency_jod')}',
                  style: StylesManager.languageLabel(
                    ColorsManager.otpActiveBorder,
                  ).copyWith(
                    fontSize: AppSizes.sp15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ],
          SizedBox(height: AppSizes.h16),
          Divider(height: 1, thickness: 1, color: colors.divider),
          SizedBox(height: AppSizes.h14),
          if (order.hasPriceOffer)
            _PriceOfferActions(
              onDetails: onDetails,
              onAccept: onAccept,
              onReject: onReject,
            )
          else
            _DetailsButton(
              labelKey: order.detailsCtaKey ?? 'orders_cta_request_details',
              onTap: onDetails,
            ),
        ],
      ),
    );
  }
}

class _DetailsButton extends StatelessWidget {
  const _DetailsButton({required this.labelKey, required this.onTap});

  final String labelKey;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Material(
      color: ColorsManager.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.rFull),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: AppSizes.h14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSizes.rFull),
            border: Border.all(color: colors.tileBorder, width: AppSizes.w(1)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Text first so in RTL the eye sits to the left of the label.
              Text(
                context.displayText(labelKey),
                style: StylesManager.subtitleRegular(colors.onSurface).copyWith(
                  fontSize: AppSizes.sp14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(width: AppSizes.p8),
              AppAssetIcon(
                AssetsManager.eyeIcon,
                size: AppSizes.sp14,
                color: colors.onSurface,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriceOfferActions extends StatelessWidget {
  const _PriceOfferActions({
    required this.onDetails,
    this.onAccept,
    this.onReject,
  });

  final VoidCallback onDetails;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    // RTL: Accept (start/right) → Reject → details eye (end/left).
    return Row(
      children: [
        Expanded(
          child: _ActionPill(
            labelKey: 'orders_accept',
            background: ColorsManager.success,
            icon: Icons.check_rounded,
            onTap: onAccept,
          ),
        ),
        SizedBox(width: AppSizes.p8),
        Expanded(
          child: _ActionPill(
            labelKey: 'orders_reject',
            background: ColorsManager.error,
            icon: Icons.close_rounded,
            onTap: onReject,
          ),
        ),
        SizedBox(width: AppSizes.p8),
        _CircleIconButton(
          onTap: onDetails,
          background: context.isDarkMode ? colors.surface : ColorsManager.white,
          borderColor: colors.tileBorder,
          child: AppAssetIcon(
            AssetsManager.eyeIcon,
            size: AppSizes.sp14,
            color: colors.onSurface,
          ),
        ),
      ],
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill({
    required this.labelKey,
    required this.background,
    required this.icon,
    this.onTap,
  });

  final String labelKey;
  final Color background;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final iconSize = AppSizes.w(18);

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(AppSizes.rFull),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.rFull),
        child: SizedBox(
          height: AppSizes.h(44),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSizes.p10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Label first → in RTL text sits on the right; white badge on the left.
                Flexible(
                  child: Text(
                    context.displayText(labelKey),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: StylesManager.subtitleRegular(ColorsManager.white)
                        .copyWith(
                      fontSize: AppSizes.sp14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SizedBox(width: AppSizes.p6),
                Container(
                  width: iconSize,
                  height: iconSize,
                  decoration: const BoxDecoration(
                    color: ColorsManager.white,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    icon,
                    color: background,
                    size: AppSizes.sp10,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.onTap,
    required this.child,
    required this.background,
    this.borderColor,
  });

  final VoidCallback onTap;
  final Widget child;
  final Color background;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      shape: CircleBorder(
        side: borderColor == null
            ? BorderSide.none
            : BorderSide(color: borderColor!, width: AppSizes.w(1)),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: AppSizes.w(44),
          height: AppSizes.w(44),
          child: Center(child: child),
        ),
      ),
    );
  }
}
