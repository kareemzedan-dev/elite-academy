import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';
import 'package:elite_academy/core/widgets/sheet_drag_handle.dart';

class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.body,
    this.appBarTitle,
    this.showBackButton = false,
    this.onBack,
    this.footer,
    this.resizeToAvoidBottomInset = true,
    this.showBottomDecoration = false,
  });

  final Widget body;
  final String? appBarTitle;
  final bool showBackButton;
  final VoidCallback? onBack;
  final Widget? footer;
  final bool resizeToAvoidBottomInset;
  final bool showBottomDecoration;

  @override
  Widget build(BuildContext context) {
    AppSizes.init(context);
    final colors = context.appColors;
    final hasHeader = appBarTitle != null || showBackButton;

    return Scaffold(
      backgroundColor: colors.scaffoldBackground,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      body: Column(
        children: [
          ColoredBox(
            color: colors.scaffoldBackground,
            child: SafeArea(
              bottom: false,
              child: SizedBox(
                height: hasHeader ? AppSizes.h(56) : AppSizes.h(24),
                width: double.infinity,
                child: hasHeader
                    ? Padding(
                        padding: EdgeInsets.symmetric(horizontal: AppSizes.p16),
                        child: Row(
                          children: [
                            if (showBackButton)
                              _AuthBackButton(
                                onPressed: onBack ??
                                    () {
                                      Navigator.of(context).maybePop();
                                    },
                              )
                            else
                              SizedBox(width: AppSizes.w40),
                            SizedBox(width: AppSizes.p12),
                            Expanded(
                              child: appBarTitle == null
                                  ? const SizedBox.shrink()
                                  : Text(
                                      appBarTitle!,
                                      textAlign: TextAlign.center,
                                      style: StylesManager.titleBold(
                                        ColorsManager.white,
                                      ).copyWith(fontSize: AppSizes.sp18),
                                    ),
                            ),
                            SizedBox(width: AppSizes.p12),
                            SizedBox(width: AppSizes.w40),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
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
                boxShadow: [
                  BoxShadow(
                    color: colors.onSurface.withValues(alpha: 0.06),
                    blurRadius: AppSizes.w(20),
                    offset: Offset(0, -AppSizes.h(4)),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  if (showBottomDecoration)
                    PositionedDirectional(
                      start: 0,
                      bottom: 0,
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: 0.35,
                          child: Image.asset(
                            AssetsManager.bottomFlower,
                            width: AppSizes.w(120),
                            fit: BoxFit.contain,
                            matchTextDirection: false,
                          ),
                        ),
                      ),
                    ),
                  Column(
                    children: [
                      SizedBox(height: AppSizes.h12),
                      const SheetDragHandle(),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: EdgeInsetsDirectional.only(
                            start: AppSizes.p24,
                            end: AppSizes.p24,
                            top: AppSizes.h16,
                            bottom: AppSizes.h24,
                          ),
                          child: body,
                        ),
                      ),
                      if (footer != null)
                        Padding(
                          padding: EdgeInsetsDirectional.only(
                            start: AppSizes.p24,
                            end: AppSizes.p24,
                            bottom: AppSizes.h24,
                          ),
                          child: footer,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthBackButton extends StatelessWidget {
  const _AuthBackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Material(
      color: isDark
          ? colors.surface
          : colors.buttonBackground.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          width: AppSizes.w40,
          height: AppSizes.w40,
          child: AppBackIcon(
            color: isDark ? colors.onSurface : ColorsManager.white,
            size: AppSizes.sp22,
          ),
        ),
      ),
    );
  }
}
