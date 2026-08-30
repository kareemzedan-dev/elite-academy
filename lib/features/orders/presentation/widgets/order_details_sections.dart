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
import 'package:elite_academy/features/services/presentation/widgets/service_shared_widgets.dart';

/// Shared order-details building blocks reused across detail variants.
class OrderServiceSummaryCard extends StatelessWidget {
  const OrderServiceSummaryCard({
    super.key,
    required this.titleKey,
    required this.imageAsset,
    this.circularImage = true,
  });

  final String titleKey;
  final String imageAsset;
  final bool circularImage;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final size = AppSizes.w(72);

    final image = AppRemoteImage(
      src: imageAsset,
      width: size,
      height: size,
      fit: BoxFit.cover,
      titleHint: titleKey,
      fallbackSeed: titleKey,
    );

    return Container(
      padding: EdgeInsets.all(AppSizes.p12),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : ColorsManager.white,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        border: Border.all(color: colors.tileBorder),
      ),
      child: Row(
        children: [
          circularImage
              ? ClipOval(child: image)
              : ClipRRect(
                  borderRadius: BorderRadius.circular(AppSizes.r12),
                  child: image,
                ),
          SizedBox(width: AppSizes.p12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('service_label'),
                  style: StylesManager.subtitleRegular(colors.subtitle)
                      .copyWith(fontSize: AppSizes.sp12),
                ),
                SizedBox(height: AppSizes.h6),
                Text(
                  context.displayText(titleKey),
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

class OrderTextSection extends StatelessWidget {
  const OrderTextSection({
    super.key,
    required this.titleKey,
    required this.bodyKey,
    this.iconAsset,
  });

  final String titleKey;
  final String bodyKey;
  final String? iconAsset;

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ServiceFormSectionHeader(
            labelKey: titleKey,
            iconAsset: iconAsset ?? AssetsManager.briefcaseIcon,
          ),
          SizedBox(height: AppSizes.h10),
          Text(
            context.displayText(bodyKey),
            textAlign: TextAlign.start,
            style: StylesManager.subtitleRegular(colors.subtitle).copyWith(
              fontSize: AppSizes.sp13,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}

class OrderFileSection extends StatelessWidget {
  const OrderFileSection({
    super.key,
    required this.titleKey,
    required this.attachment,
    this.iconAsset,
    this.onDownload,
    this.onPreview,
  });

  final String titleKey;
  final OrderAttachment attachment;
  final String? iconAsset;
  final VoidCallback? onDownload;
  final VoidCallback? onPreview;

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ServiceFormSectionHeader(
            labelKey: titleKey,
            iconAsset: iconAsset ?? AssetsManager.documentIcon,
          ),
          SizedBox(height: AppSizes.h12),
          OrderFileRow(
            attachment: attachment,
            onDownload: onDownload,
            onPreview: onPreview,
          ),
        ],
      ),
    );
  }
}

class OrderFileRow extends StatelessWidget {
  const OrderFileRow({
    super.key,
    required this.attachment,
    this.onDownload,
    this.onPreview,
    this.compact = false,
  });

  final OrderAttachment attachment;
  final VoidCallback? onDownload;
  final VoidCallback? onPreview;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Container(
      padding: EdgeInsets.all(AppSizes.p12),
      decoration: BoxDecoration(
        color: isDark ? colors.sheet : ColorsManager.white,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.black.withValues(alpha: 0.04),
            blurRadius: AppSizes.w(8),
            offset: Offset(0, AppSizes.h(2)),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: AppSizes.w40,
            height: AppSizes.w40,
            decoration: BoxDecoration(
              color: ColorsManager.lightGray,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: AppAssetIcon(
              AssetsManager.documentIcon,
              size: AppSizes.sp18,
              color: ColorsManager.primary,
            ),
          ),
          SizedBox(width: AppSizes.p10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attachment.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: StylesManager.languageLabel(colors.onSurface).copyWith(
                    fontSize: AppSizes.sp13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: AppSizes.h4),
                Text(
                  attachment.sizeLabel,
                  style: StylesManager.subtitleRegular(colors.subtitle)
                      .copyWith(fontSize: AppSizes.sp11),
                ),
              ],
            ),
          ),
          // RTL end (left): Download outermost, Eye beside it (matches reference).
          _RoundAction(
            onTap: onPreview,
            background: context.isDarkMode
                ? colors.surface
                : const Color(0xFFF3EEE6),
            child: AppAssetIcon(
              AssetsManager.eyeIcon,
              size: AppSizes.sp14,
              color: ColorsManager.otpActiveBorder,
            ),
          ),
          SizedBox(width: AppSizes.p8),
          _RoundAction(
            onTap: onDownload,
            background: ColorsManager.primary,
            child: AppAssetIcon(
              AssetsManager.downloadIcon,
              size: AppSizes.sp14,
              color: ColorsManager.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.onTap,
    required this.background,
    required this.child,
  });

  final VoidCallback? onTap;
  final Color background;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onTap == null ? 0.45 : 1,
      child: Material(
        color: background,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: AppSizes.w(36),
            height: AppSizes.w(36),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

class OrderInfoBanner extends StatelessWidget {
  const OrderInfoBanner({super.key, required this.textKey});

  final String textKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.p16,
        vertical: AppSizes.p14,
      ),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : ColorsManager.lightGray,
        borderRadius: BorderRadius.circular(AppSizes.r16),
      ),
      child: Text(
        context.displayText(textKey),
        textAlign: TextAlign.center,
        style: StylesManager.subtitleRegular(colors.onSurface).copyWith(
          fontSize: AppSizes.sp13,
          height: 1.55,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
