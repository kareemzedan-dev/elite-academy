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
import 'package:elite_academy/features/checkout/domain/entities/order_summary_data.dart';

class OrderCourseCard extends StatelessWidget {
  const OrderCourseCard({super.key, required this.data});

  final OrderSummaryData data;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Container(
      padding: EdgeInsets.all(AppSizes.p12),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : ColorsManager.white,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        border: Border.all(color: colors.tileBorder.withValues(alpha: 0.9)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.r12),
            child: AppRemoteImage(
              src: data.imageAsset,
              width: AppSizes.w(96),
              height: AppSizes.h(72),
              fit: BoxFit.cover,
              titleHint: data.titleKey,
              fallbackSeed: data.courseId ?? data.orderId ?? data.titleKey,
            ),
          ),
          SizedBox(width: AppSizes.p12),
          Expanded(
            child: data.isService
                ? Column(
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
                        context.displayText(data.titleKey),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: StylesManager.languageLabel(colors.onSurface)
                            .copyWith(
                          fontSize: AppSizes.sp14,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          AppAssetIcon(
                            AssetsManager.starIcon,
                            size: AppSizes.sp14,
                            color: ColorsManager.accent,
                          ),
                          SizedBox(width: AppSizes.p4),
                          Text(
                            context.tr(
                              'order_summary_rating',
                              args: [
                                data.rating.toStringAsFixed(1),
                                data.maxRating.toStringAsFixed(1),
                              ],
                            ),
                            style:
                                StylesManager.subtitleRegular(colors.subtitle)
                                    .copyWith(fontSize: AppSizes.sp12),
                          ),
                        ],
                      ),
                      SizedBox(height: AppSizes.h6),
                      Text(
                        context.displayText(data.titleKey),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: StylesManager.languageLabel(colors.onSurface)
                            .copyWith(
                          fontSize: AppSizes.sp14,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                      SizedBox(height: AppSizes.h6),
                      Text(
                        context.tr(
                          'order_summary_stats',
                          args: [
                            '${data.lecturesCount}',
                            '${data.hoursCount}',
                          ],
                        ),
                        style: StylesManager.subtitleRegular(colors.subtitle)
                            .copyWith(fontSize: AppSizes.sp12),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
