import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/services/locale_service.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';
import 'package:elite_academy/core/widgets/app_constrained_content.dart';
import 'package:elite_academy/core/widgets/sheet_drag_handle.dart';
import 'package:elite_academy/core/widgets/vertically_centered_scroll_view.dart';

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
                height: AppSizes.h(56),
                width: double.infinity,
                child: Padding(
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
                      const _AuthLanguageButton(),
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
                  SafeArea(
                    top: false,
                    child: Column(
                      children: [
                        SizedBox(height: AppSizes.h12),
                        const SheetDragHandle(),
                        Expanded(
                          child: VerticallyCenteredScrollView(
                            padding: EdgeInsetsDirectional.only(
                              start: AppSizes.p24,
                              end: AppSizes.p24,
                              top: AppSizes.h16,
                              bottom: AppSizes.h16,
                            ),
                            child: AppConstrainedContent(child: body),
                            bottom: footer == null
                                ? null
                                : AppConstrainedContent(
                                    child: Padding(
                                      padding: EdgeInsets.only(
                                        top: AppSizes.h24,
                                      ),
                                      child: footer,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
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

class _AuthLanguageButton extends StatelessWidget {
  const _AuthLanguageButton();

  Future<void> _swap(BuildContext context) async {
    final next = context.locale.languageCode == 'ar'
        ? const Locale('en')
        : const Locale('ar');
    await context.setLocale(next);
    await LocaleService.saveLocale(next);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final code = context.locale.languageCode == 'ar' ? 'AR' : 'EN';

    return Semantics(
      button: true,
      label: 'profile_app_language'.tr(),
      child: Material(
        color: isDark
            ? colors.surface
            : colors.buttonBackground.withValues(alpha: 0.9),
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _swap(context),
          child: SizedBox(
            height: AppSizes.w40,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSizes.p10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppAssetIcon(
                    AssetsManager.languageSolidIcon,
                    size: AppSizes.sp18,
                    color: isDark ? colors.onSurface : ColorsManager.white,
                  ),
                  SizedBox(width: AppSizes.p6),
                  Text(
                    code,
                    style: StylesManager.languageLabel(
                      isDark ? colors.onSurface : ColorsManager.white,
                    ).copyWith(
                      fontSize: AppSizes.sp12,
                      fontWeight: FontWeight.w700,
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
