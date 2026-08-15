import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/sheet_drag_handle.dart';

class AuthSuccessSheet extends StatelessWidget {
  const AuthSuccessSheet({
    super.key,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onPrimaryPressed,
  });

  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback onPrimaryPressed;

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String buttonLabel,
    required VoidCallback onPrimaryPressed,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ColorsManager.transparent,
      builder: (_) => AuthSuccessSheet(
        title: title,
        subtitle: subtitle,
        buttonLabel: buttonLabel,
        onPrimaryPressed: onPrimaryPressed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      width: double.infinity,
      padding: EdgeInsetsDirectional.only(
        start: AppSizes.p24,
        end: AppSizes.p24,
        top: AppSizes.p12,
        bottom: AppSizes.h32,
      ),
      decoration: BoxDecoration(
        color: colors.sheet,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.r32)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetDragHandle(),
            SizedBox(height: AppSizes.h32),
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: AppSizes.w(96),
                  height: AppSizes.w(96),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ColorsManager.successSoft.withValues(alpha: 0.7),
                  ),
                ),
                Container(
                  width: AppSizes.w(64),
                  height: AppSizes.w(64),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: ColorsManager.success,
                  ),
                  child: AppIcon(
                    Icons.check,
                    color: ColorsManager.white,
                    size: AppSizes.sp32,
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSizes.h24),
            Text(
              title,
              textAlign: TextAlign.center,
              style: StylesManager.titleBold(colors.onSurface),
            ),
            SizedBox(height: AppSizes.h12),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: StylesManager.subtitleRegular(colors.subtitle),
            ),
            SizedBox(height: AppSizes.h32),
            PrimaryButton(
              label: buttonLabel,
              leading: AppAssetIcon.action(
                AssetsManager.homeIcon,
                color: colors.buttonForeground,
              ),
              onPressed: onPrimaryPressed,
            ),
          ],
        ),
      ),
    );
  }
}
