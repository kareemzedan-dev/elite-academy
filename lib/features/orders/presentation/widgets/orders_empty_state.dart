import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';

class OrdersEmptyState extends StatelessWidget {
  const OrdersEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: AppSizes.p16),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: AppSizes.p20,
            vertical: AppSizes.h28,
          ),
          decoration: BoxDecoration(
            color: isDark ? colors.surface : ColorsManager.lightGray,
            borderRadius: BorderRadius.circular(AppSizes.r24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                AssetsManager.ordersEmptyIllustration,
                width: AppSizes.w(200),
                fit: BoxFit.contain,
                matchTextDirection: false,
              ),
              SizedBox(height: AppSizes.h20),
              Text(
                context.tr('orders_empty_title'),
                textAlign: TextAlign.center,
                style: StylesManager.titleBold(colors.onSurface).copyWith(
                  fontSize: AppSizes.sp18,
                ),
              ),
              SizedBox(height: AppSizes.h10),
              Text(
                context.tr('orders_empty_subtitle'),
                textAlign: TextAlign.center,
                style: StylesManager.subtitleRegular(colors.subtitle).copyWith(
                  fontSize: AppSizes.sp13,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
