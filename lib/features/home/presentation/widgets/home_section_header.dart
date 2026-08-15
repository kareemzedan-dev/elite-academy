import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';

class HomeSectionHeader extends StatelessWidget {
  const HomeSectionHeader({
    super.key,
    required this.titleKey,
    this.leadingIconAsset,
    this.leadingIcon,
    this.onViewAll,
  });

  final String titleKey;
  final String? leadingIconAsset;
  final Widget? leadingIcon;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Row(
      children: [
        if (leadingIcon != null) ...[
          leadingIcon!,
          SizedBox(width: AppSizes.p6),
        ] else if (leadingIconAsset != null) ...[
          AppAssetIcon(
            leadingIconAsset!,
            size: AppSizes.iconField,
            color: ColorsManager.otpActiveBorder,
          ),
          SizedBox(width: AppSizes.p6),
        ],
        Expanded(
          child: Text(
            titleKey.tr(),
            style: StylesManager.languageLabel(colors.onSurface)
                .copyWith(fontSize: AppSizes.sp16),
          ),
        ),
        Material(
          color: colors.sheet,
          borderRadius: BorderRadius.circular(AppSizes.rFull),
          child: InkWell(
            onTap: onViewAll ?? () {},
            borderRadius: BorderRadius.circular(AppSizes.rFull),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppSizes.p12,
                vertical: AppSizes.p6,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSizes.rFull),
                border: Border.all(color: colors.divider),
              ),
              child: Text(
                'home_view_all'.tr(),
                style: StylesManager.subtitleRegular(colors.onSurface).copyWith(
                  fontSize: AppSizes.sp12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
