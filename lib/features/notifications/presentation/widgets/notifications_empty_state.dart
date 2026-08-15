import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';

class NotificationsEmptyState extends StatelessWidget {
  const NotificationsEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSizes.p32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              AssetsManager.notificationsEmptyIllustration,
              width: AppSizes.w(220),
              fit: BoxFit.contain,
              matchTextDirection: false,
            ),
            SizedBox(height: AppSizes.h24),
            Text(
              context.tr('notifications_empty_title'),
              textAlign: TextAlign.center,
              style: StylesManager.subtitleRegular(ColorsManager.gray).copyWith(
                fontSize: AppSizes.sp16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
