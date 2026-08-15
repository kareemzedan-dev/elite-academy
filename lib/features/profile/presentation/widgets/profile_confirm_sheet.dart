import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/secondary_button.dart';
import 'package:elite_academy/core/widgets/sheet_drag_handle.dart';

class ProfileConfirmSheet extends StatelessWidget {
  const ProfileConfirmSheet({
    super.key,
    required this.illustrationAsset,
    required this.titleKey,
    required this.subtitleKey,
    required this.primaryLabelKey,
    required this.secondaryLabelKey,
    required this.onPrimary,
    required this.onSecondary,
    this.child,
    this.secondaryForeground,
    this.secondaryIcon,
  });

  final String illustrationAsset;
  final String titleKey;
  final String subtitleKey;
  final String primaryLabelKey;
  final String secondaryLabelKey;
  final VoidCallback onPrimary;
  final VoidCallback onSecondary;
  final Widget? child;
  final Color? secondaryForeground;
  final Widget? secondaryIcon;

  static Future<T?> show<T>(
    BuildContext context, {
    required Widget sheet,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ColorsManager.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(ctx).bottom,
        ),
        child: sheet,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      width: double.infinity,
      padding: EdgeInsetsDirectional.only(
        start: AppSizes.p20,
        end: AppSizes.p20,
        top: AppSizes.p12,
        bottom: AppSizes.h24,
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
            SizedBox(height: AppSizes.h20),
            Image.asset(
              illustrationAsset,
              height: AppSizes.h(140),
              fit: BoxFit.contain,
              matchTextDirection: false,
            ),
            SizedBox(height: AppSizes.h16),
            Text(
              titleKey.tr(),
              textAlign: TextAlign.center,
              style: StylesManager.titleBold(colors.onSurface).copyWith(
                fontSize: AppSizes.sp20,
              ),
            ),
            SizedBox(height: AppSizes.h8),
            Text(
              subtitleKey.tr(),
              textAlign: TextAlign.center,
              style: StylesManager.subtitleRegular(colors.subtitle).copyWith(
                fontSize: AppSizes.sp14,
                height: 1.5,
              ),
            ),
            if (child != null) ...[
              SizedBox(height: AppSizes.h20),
              child!,
            ],
            SizedBox(height: AppSizes.h24),
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: primaryLabelKey.tr(),
                    onPressed: onPrimary,
                  ),
                ),
                SizedBox(width: AppSizes.p10),
                Expanded(
                  child: SecondaryButton(
                    onPressed: onSecondary,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (secondaryIcon != null) ...[
                          secondaryIcon!,
                          SizedBox(width: AppSizes.p6),
                        ],
                        Flexible(
                          child: Text(
                            secondaryLabelKey.tr(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: StylesManager.buttonLabel(
                              secondaryForeground ?? colors.onSurface,
                            ).copyWith(fontSize: AppSizes.sp14),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
