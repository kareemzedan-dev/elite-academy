import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';

enum ScreenProtectionOverlayMode {
  /// Solid black cover for app-switcher snapshots (no message needed).
  appSwitcher,

  /// Message while screen recording / mirroring is active.
  screenCapture,
}

/// Full-window privacy cover used for capture detection and app-switcher.
class ScreenProtectionOverlay extends StatelessWidget {
  const ScreenProtectionOverlay({
    super.key,
    required this.mode,
  });

  final ScreenProtectionOverlayMode mode;

  @override
  Widget build(BuildContext context) {
    final showMessage = mode == ScreenProtectionOverlayMode.screenCapture;

    return Material(
      color: ColorsManager.black,
      child: showMessage
          ? SafeArea(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSizes.p24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.screen_lock_portrait_rounded,
                        color: ColorsManager.white,
                        size: AppSizes.sp(48),
                      ),
                      SizedBox(height: AppSizes.h16),
                      Text(
                        context.tr('screen_protection_capture_title'),
                        textAlign: TextAlign.center,
                        style: StylesManager.titleBold(ColorsManager.white),
                      ),
                      SizedBox(height: AppSizes.h8),
                      Text(
                        context.tr('screen_protection_capture_body'),
                        textAlign: TextAlign.center,
                        style: StylesManager.subtitleRegular(
                          ColorsManager.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : const SizedBox.expand(),
    );
  }
}
