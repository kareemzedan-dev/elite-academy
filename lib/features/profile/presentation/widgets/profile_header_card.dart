import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/user_avatar.dart';
import 'package:elite_academy/features/profile/domain/entities/profile_user.dart';

class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({
    super.key,
    required this.user,
    required this.onEdit,
  });

  final ProfileUser user;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final avatarSize = AppSizes.w(52);
    final editSize = AppSizes.w(30);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.p14,
        vertical: AppSizes.p12,
      ),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : ColorsManager.fieldFill,
        borderRadius: BorderRadius.circular(AppSizes.r28),
        border: Border.all(color: colors.tileBorder, width: AppSizes.w(1)),
      ),
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(AppSizes.r28),
        child: Row(
        children: [
          // RTL start = right: avatar with double ring.
          Container(
            width: avatarSize + AppSizes.w(6),
            height: avatarSize + AppSizes.w(6),
            padding: EdgeInsets.all(AppSizes.w(2)),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: colors.tileBorder,
                width: AppSizes.w(1.2),
              ),
            ),
            child: Container(
              padding: EdgeInsets.all(AppSizes.w(2)),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: ColorsManager.white,
              ),
              child: UserAvatar(
                name: user.nameKey,
                imageUrl: user.avatarSrc,
                size: avatarSize - AppSizes.w(4),
              ),
            ),
          ),
          SizedBox(width: AppSizes.p12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.nameKey.trOrRaw(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: StylesManager.languageLabel(colors.onSurface).copyWith(
                    fontSize: AppSizes.sp15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: AppSizes.h4),
                Text(
                  user.emailKey.trOrRaw(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: StylesManager.subtitleRegular(
                    ColorsManager.otpActiveBorder,
                  ).copyWith(
                    fontSize: AppSizes.sp12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: AppSizes.p8),
          // RTL end = left: edit control (asset already includes navy circle).
          Material(
            color: ColorsManager.transparent,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onEdit,
              customBorder: const CircleBorder(),
              child: SizedBox(
                width: editSize,
                height: editSize,
                child: AppAssetIcon(
                  AssetsManager.editIcon,
                  size: editSize,
                ),
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}
