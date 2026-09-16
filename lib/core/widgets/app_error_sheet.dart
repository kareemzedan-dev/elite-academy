import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/error/failure_message.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/sheet_drag_handle.dart';

/// Localized API/auth error popup (bottom sheet).
class AppErrorSheet extends StatelessWidget {
  const AppErrorSheet({
    super.key,
    required this.message,
  });

  final String message;

  static Future<void> show(
    BuildContext context, {
    required String message,
  }) {
    if (message.trim().isEmpty) return Future.value();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ColorsManager.transparent,
      builder: (_) => AppErrorSheet(message: message),
    );
  }

  static Future<void> showFailure(BuildContext context, Failure failure) {
    return show(context, message: failureMessage(failure));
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
            SizedBox(height: AppSizes.h28),
            Container(
              width: AppSizes.w(64),
              height: AppSizes.w(64),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: ColorsManager.error,
              ),
              child: AppIcon(
                Icons.error_outline_rounded,
                color: ColorsManager.white,
                size: AppSizes.sp32,
              ),
            ),
            SizedBox(height: AppSizes.h20),
            Text(
              'error_title'.tr(),
              textAlign: TextAlign.center,
              style: StylesManager.titleBold(colors.onSurface),
            ),
            SizedBox(height: AppSizes.h12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: StylesManager.subtitleRegular(colors.subtitle).copyWith(
                height: 1.5,
              ),
            ),
            SizedBox(height: AppSizes.h28),
            PrimaryButton(
              label: 'error_ok'.tr(),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showFailurePopup(BuildContext context, Failure failure) {
  return AppErrorSheet.showFailure(context, failure);
}

Future<void> showErrorPopup(BuildContext context, String message) {
  return AppErrorSheet.show(context, message: localizeErrorText(message));
}
