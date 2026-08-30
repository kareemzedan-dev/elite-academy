import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_remote_image.dart';
import 'package:elite_academy/features/services/domain/entities/service_item.dart';

class ServicePriceTag extends StatelessWidget {
  const ServicePriceTag({super.key, required this.service});

  final ServiceItem service;

  @override
  Widget build(BuildContext context) {
    if (service.isQuote) {
      return SizedBox(
        height: AppSizes.h(28),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: AppSizes.p10,
              vertical: AppSizes.h6,
            ),
            decoration: BoxDecoration(
              color: ColorsManager.otpActiveFill,
              borderRadius: BorderRadius.circular(AppSizes.rFull),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: AppSizes.w(6),
                  height: AppSizes.w(6),
                  decoration: const BoxDecoration(
                    color: ColorsManager.otpActiveBorder,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: AppSizes.p6),
                Flexible(
                  child: Text(
                    context.tr('service_custom_quote'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: StylesManager.languageLabel(
                      ColorsManager.otpActiveBorder,
                    ).copyWith(
                      fontSize: AppSizes.sp11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final price = service.listPrice ?? service.startingPrice ?? '0';
    return SizedBox(
      height: AppSizes.h(28),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text.rich(
          TextSpan(
            style: StylesManager.subtitleRegular(context.appColors.subtitle)
                .copyWith(fontSize: AppSizes.sp12),
            children: [
              TextSpan(text: '${context.tr('service_starts_from')} '),
              TextSpan(
                text: '$price ${context.tr('course_details_currency_jod')}',
                style: StylesManager.languageLabel(
                  ColorsManager.otpActiveBorder,
                ).copyWith(
                  fontSize: AppSizes.sp12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

class ServiceCard extends StatelessWidget {
  const ServiceCard({
    super.key,
    required this.service,
    required this.onTap,
  });

  final ServiceItem service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Material(
      color: ColorsManager.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        child: Ink(
          decoration: BoxDecoration(
            color: isDark ? colors.surface : ColorsManager.white,
            borderRadius: BorderRadius.circular(AppSizes.r16),
            boxShadow: [
              BoxShadow(
                color: ColorsManager.black.withValues(alpha: 0.06),
                blurRadius: AppSizes.w(12),
                offset: Offset(0, AppSizes.h(3)),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.r16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(
                  aspectRatio: 1.15,
                  child: AppRemoteImage(
                    src: service.imageAsset,
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.fitWidth,
                  ),
                ),
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: AppSizes.p12,
                    end: AppSizes.p12,
                    top: AppSizes.h4,
                    bottom: AppSizes.h10,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: AppSizes.h(36),
                        child: Text(
                          context.displayText(service.titleKey),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: StylesManager.languageLabel(colors.onSurface)
                              .copyWith(
                            fontSize: AppSizes.sp13,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                          ),
                        ),
                      ),
                      SizedBox(height: AppSizes.h4),
                      ServicePriceTag(service: service),
                    ],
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
