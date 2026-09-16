import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';
import 'package:elite_academy/features/profile/presentation/widgets/profile_icon_badge.dart';
import 'package:elite_academy/features/support/domain/entities/support_models.dart';

class ContactChannelCard extends StatelessWidget {
  const ContactChannelCard({
    super.key,
    required this.channel,
    required this.onTap,
  });

  final ContactChannel channel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Material(
      color: isDark ? colors.surface : ColorsManager.white,
      borderRadius: BorderRadius.circular(AppSizes.r20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.r20),
        child: Container(
          padding: EdgeInsets.all(AppSizes.p14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSizes.r20),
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
              ProfileIconBadge(
                asset: channel.iconAsset,
                size: AppSizes.w(44),
                iconSize: AppSizes.sp20,
              ),
              SizedBox(width: AppSizes.p12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      channel.titleKey.tr(),
                      style: StylesManager.languageLabel(colors.onSurface)
                          .copyWith(
                            fontSize: AppSizes.sp14,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    SizedBox(height: AppSizes.h4),
                    Text(
                      context.displayText(channel.subtitleKey),
                      style: StylesManager.subtitleRegular(
                        colors.subtitle,
                      ).copyWith(fontSize: AppSizes.sp12),
                    ),
                  ],
                ),
              ),
              Container(
                width: AppSizes.w(40),
                height: AppSizes.w(32),
                decoration: BoxDecoration(
                  color: ColorsManager.transparent,
                  borderRadius: BorderRadius.circular(AppSizes.rFull),
                  border: Border.all(color: colors.tileBorder),
                ),
                child: AppIcon(
                  Directionality.of(context) == ui.TextDirection.rtl
                      ? Icons.chevron_left
                      : Icons.chevron_right,
                  size: AppSizes.sp18,
                  color: colors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
