import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';

/// Full-screen gate when an emulator / Simulator is detected.
///
/// No navigation, courses, or video surfaces are reachable from here.
class VirtualDeviceBlockedView extends StatelessWidget {
  const VirtualDeviceBlockedView({super.key});

  @override
  Widget build(BuildContext context) {
    AppSizes.init(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: ColorsManager.primaryDark,
      ),
      child: Scaffold(
        backgroundColor: ColorsManager.primaryDark,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSizes.p24),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.phonelink_erase_rounded,
                    color: ColorsManager.accent,
                    size: AppSizes.sp(56),
                  ),
                  SizedBox(height: AppSizes.h20),
                  Text(
                    context.tr('virtual_device_blocked_title'),
                    textAlign: TextAlign.center,
                    style: StylesManager.titleBold(ColorsManager.white),
                  ),
                  SizedBox(height: AppSizes.h12),
                  Text(
                    context.tr('virtual_device_blocked_body'),
                    textAlign: TextAlign.center,
                    style: StylesManager.subtitleRegular(
                      ColorsManager.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
