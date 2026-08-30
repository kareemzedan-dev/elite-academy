import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';

enum FeatureBackStyle {
  /// Circular navy control with white chevron (categories).
  navy,

  /// Circular white control with navy chevron (category courses).
  light,
}

/// Shared navy header + rounded sheet used by catalog / search flows.
class FeatureSheetScaffold extends StatelessWidget {
  const FeatureSheetScaffold({
    super.key,
    required this.title,
    required this.body,
    this.onBack,
    this.backStyle = FeatureBackStyle.navy,
    this.trailing,
    this.footer,
    this.showHandle = false,
  });

  final String title;
  final Widget body;
  final VoidCallback? onBack;
  final FeatureBackStyle backStyle;
  final Widget? trailing;
  final Widget? footer;
  final bool showHandle;

  @override
  Widget build(BuildContext context) {
    AppSizes.init(context);
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.scaffoldBackground,
      resizeToAvoidBottomInset: true,
      body: Column(
        children: [
          ColoredBox(
            color: colors.scaffoldBackground,
            child: SafeArea(
              bottom: false,
              child: SizedBox(
                height: AppSizes.h(56),
                width: double.infinity,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSizes.p16),
                  child: Row(
                    children: [
                      _FeatureBackButton(
                        style: backStyle,
                        onPressed: onBack ??
                            () => Navigator.of(context).maybePop(),
                      ),
                      Expanded(
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: StylesManager.titleBold(
                            ColorsManager.white,
                          ).copyWith(fontSize: AppSizes.sp18),
                        ),
                      ),
                      SizedBox(
                        width: AppSizes.w40,
                        child: trailing,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: colors.sheet,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppSizes.r32),
                ),
              ),
              child: Column(
                children: [
                  if (showHandle) ...[
                    SizedBox(height: AppSizes.h12),
                    // Inline handle to avoid unused import when false.
                    Center(
                      child: Container(
                        width: AppSizes.w(40),
                        height: AppSizes.h(4),
                        decoration: BoxDecoration(
                          color: colors.handle,
                          borderRadius: BorderRadius.circular(AppSizes.rFull),
                        ),
                      ),
                    ),
                  ],
                  Expanded(child: body),
                  ?footer,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureBackButton extends StatelessWidget {
  const _FeatureBackButton({
    required this.style,
    required this.onPressed,
  });

  final FeatureBackStyle style;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    final Color bg;
    final Color iconColor;
    BorderSide? side;

    switch (style) {
      case FeatureBackStyle.navy:
        bg = colors.buttonBackground.withValues(alpha: 0.9);
        iconColor =  ColorsManager.white;
        side = BorderSide(
          color: ColorsManager.white.withValues(alpha: 0.35),
          width: AppSizes.w(1),
        );
      case FeatureBackStyle.light:
          side = BorderSide(
          color: ColorsManager.white.withValues(alpha: 0.35),
          width: AppSizes.w(1),
        );
        bg = ColorsManager.transparent;
        iconColor = ColorsManager.white;
    }

    return Material(
      color: bg,
      shape: CircleBorder(side: side ?? BorderSide.none),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          width: AppSizes.w40,
          height: AppSizes.w40,
          child: AppBackIcon(
            color: iconColor,
            size: AppSizes.sp22,
          ),
        ),
      ),
    );
  }
}
