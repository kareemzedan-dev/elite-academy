import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/features/notifications/domain/entities/notification_item.dart';

class NotificationListTile extends StatelessWidget {
  const NotificationListTile({super.key, required this.item});

  final NotificationItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final iconColor = item.isUnread
        ? ColorsManager.primary
        : colors.subtitle.withValues(alpha: 0.7);

    return Padding(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSizes.p16,
        vertical: AppSizes.h12,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Start side (right in RTL): bell
          Container(
            width: AppSizes.w(40),
            height: AppSizes.w(40),
            decoration: BoxDecoration(
              color: isDark ? colors.surface : const Color(0xFFF0F0F0),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: AppAssetIcon(
              AssetsManager.notificationIcon,
              size: AppSizes.iconAction,
              color: iconColor,
            ),
          ),
          SizedBox(width: AppSizes.p12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.displayText(item.titleKey),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.start,
                  style: StylesManager.languageLabel(colors.onSurface).copyWith(
                    fontSize: AppSizes.sp14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: AppSizes.h4),
                Text(
                  context.displayText(item.bodyKey),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.start,
                  style: StylesManager.subtitleRegular(colors.subtitle).copyWith(
                    fontSize: AppSizes.sp12,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: AppSizes.p8),
          // End side (left in RTL): time + unread dot further out
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                item.timeLabel,
                style: StylesManager.subtitleRegular(colors.subtitle).copyWith(
                  fontSize: AppSizes.sp10,
                ),
              ),
              if (item.isUnread) ...[
                SizedBox(width: AppSizes.p6),
                Container(
                  width: AppSizes.w(8),
                  height: AppSizes.w(8),
                  decoration: const BoxDecoration(
                    color: ColorsManager.otpActiveBorder,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
