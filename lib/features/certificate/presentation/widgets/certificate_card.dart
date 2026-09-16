import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/features/certificate/domain/entities/certificate_item.dart';

class CertificateCard extends StatelessWidget {
  const CertificateCard({super.key, required this.item, required this.onTap});

  final CertificateItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Material(
      color: isDark ? colors.surface : ColorsManager.white,
      borderRadius: BorderRadius.circular(AppSizes.r16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        child: Container(
          padding: EdgeInsets.all(AppSizes.p14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSizes.r16),
            boxShadow: [
              BoxShadow(
                color: ColorsManager.black.withValues(alpha: 0.05),
                blurRadius: AppSizes.w(12),
                offset: Offset(0, AppSizes.h(3)),
              ),
            ],
          ),
          child: Row(
            children: [
              Image.asset(
                AssetsManager.certificateCapIllustration,
                width: AppSizes.w(64),
                height: AppSizes.w(64),
                fit: BoxFit.contain,
                matchTextDirection: false,
              ),
              SizedBox(width: AppSizes.p12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.titleKey.trOrRaw(),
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
                      'certificates_completed_on'.tr(
                        args: [item.dateKey.trOrRaw()],
                      ),
                      style: StylesManager.subtitleRegular(
                        colors.subtitle,
                      ).copyWith(fontSize: AppSizes.sp12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
