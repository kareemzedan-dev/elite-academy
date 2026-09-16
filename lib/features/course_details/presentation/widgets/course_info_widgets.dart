import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/user_avatar.dart';

/// Price like `99.00 د.أ` with smaller decimals.
class CoursePriceRow extends StatelessWidget {
  const CoursePriceRow({super.key, required this.price});

  final String price;

  static const Color _gold = Color(0xFFA68A64);

  @override
  Widget build(BuildContext context) {
    final parts = price.split('.');
    final whole = parts.isNotEmpty ? parts.first : price;
    final decimal = parts.length > 1 ? '.${parts[1]}' : '.00';

    return Text.rich(
      TextSpan(
        style: StylesManager.languageLabel(_gold),
        children: [
          TextSpan(
            text: whole,
            style: TextStyle(
              fontSize: AppSizes.sp22,
              fontWeight: FontWeight.w800,
              color: _gold,
            ),
          ),
          TextSpan(
            text: decimal,
            style: TextStyle(
              fontSize: AppSizes.sp12,
              fontWeight: FontWeight.w600,
              color: _gold,
            ),
          ),
          TextSpan(
            text: ' ${context.tr('course_details_currency_jod')}',
            style: TextStyle(
              fontSize: AppSizes.sp14,
              fontWeight: FontWeight.w700,
              color: _gold,
            ),
          ),
        ],
      ),
    );
  }
}

class InstructorCard extends StatelessWidget {
  const InstructorCard({
    super.key,
    required this.nameKey,
    required this.titleKey,
    required this.avatarAsset,
    this.onChat,
  });

  final String nameKey;
  final String titleKey;

  /// Network URL when available; empty → name initial via [UserAvatar].
  final String avatarAsset;
  final VoidCallback? onChat;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final name = context.displayText(nameKey);
    final title = context.displayText(titleKey);

    return Container(
      padding: EdgeInsets.all(AppSizes.p12),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(AppSizes.r16),
      ),
      child: Row(
        children: [
          UserAvatar(
            name: name,
            imageUrl: avatarAsset,
            size: AppSizes.w(44),
          ),
          SizedBox(width: AppSizes.p12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (name.isNotEmpty)
                  Text(
                    name,
                    style: StylesManager.languageLabel(colors.onSurface).copyWith(
                      fontSize: AppSizes.sp14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                if (title.isNotEmpty) ...[
                  SizedBox(height: AppSizes.h4),
                  Text(
                    title,
                    style: StylesManager.subtitleRegular(colors.subtitle)
                        .copyWith(fontSize: AppSizes.sp12),
                  ),
                ],
              ],
            ),
          ),
          if (onChat != null) ...[
            SizedBox(width: AppSizes.p8),
            Material(
              color: ColorsManager.primary.withValues(alpha: 0.12),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onChat,
                child: SizedBox(
                  width: AppSizes.w40,
                  height: AppSizes.w40,
                  child: Center(
                    child: AppAssetIcon(
                      AssetsManager.chatIcon,
                      size: AppSizes.sp18,
                      color: ColorsManager.primary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
