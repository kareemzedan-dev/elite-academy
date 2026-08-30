import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/auth/auth_prompt_reason.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/secondary_button.dart';
import 'package:elite_academy/core/widgets/sheet_drag_handle.dart';
import 'package:elite_academy/features/authentication/presentation/views/login_view.dart';
import 'package:elite_academy/features/authentication/presentation/views/register_view.dart';

class AuthPromptSheet extends StatelessWidget {
  const AuthPromptSheet({
    super.key,
    required this.reason,
  });

  final AuthPromptReason reason;

  static Future<bool> show(
    BuildContext context, {
    AuthPromptReason reason = AuthPromptReason.generic,
  }) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ColorsManager.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(ctx).bottom,
        ),
        child: AuthPromptSheet(reason: reason),
      ),
    );
    return result == true;
  }

  String get _titleKey => switch (reason) {
        AuthPromptReason.learning => 'auth_required_title_learning',
        AuthPromptReason.orders => 'auth_required_title_orders',
        AuthPromptReason.profile => 'auth_required_title_profile',
        AuthPromptReason.favorites => 'auth_required_title_favorites',
        AuthPromptReason.enroll ||
        AuthPromptReason.checkout =>
          'auth_required_title_enroll',
        AuthPromptReason.chat => 'auth_required_title_chat',
        AuthPromptReason.notifications => 'auth_required_title_notifications',
        AuthPromptReason.certificates => 'auth_required_title_certificates',
        AuthPromptReason.referral => 'auth_required_title_referral',
        AuthPromptReason.lesson ||
        AuthPromptReason.quiz ||
        AuthPromptReason.assignment =>
          'auth_required_title_lesson',
        AuthPromptReason.generic => 'auth_required_title',
      };

  String get _subtitleKey => switch (reason) {
        AuthPromptReason.learning => 'auth_required_subtitle_learning',
        AuthPromptReason.orders => 'auth_required_subtitle_orders',
        AuthPromptReason.profile => 'auth_required_subtitle_profile',
        AuthPromptReason.favorites => 'auth_required_subtitle_favorites',
        AuthPromptReason.enroll ||
        AuthPromptReason.checkout =>
          'auth_required_subtitle_enroll',
        AuthPromptReason.chat => 'auth_required_subtitle_chat',
        AuthPromptReason.notifications => 'auth_required_subtitle_notifications',
        AuthPromptReason.certificates => 'auth_required_subtitle_certificates',
        AuthPromptReason.referral => 'auth_required_subtitle_referral',
        AuthPromptReason.lesson ||
        AuthPromptReason.quiz ||
        AuthPromptReason.assignment =>
          'auth_required_subtitle_lesson',
        AuthPromptReason.generic => 'auth_required_subtitle',
      };

  Future<void> _openLogin(BuildContext context) async {
    final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => const LoginView(asGate: true),
      ),
    );
    if (context.mounted && ok == true) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _openRegister(BuildContext context) async {
    final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => const RegisterView(asGate: true),
      ),
    );
    if (context.mounted && ok == true) {
      Navigator.of(context).pop(true);
    }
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
              AssetsManager.logoutIllustration,
              height: AppSizes.h(120),
              fit: BoxFit.contain,
              matchTextDirection: false,
            ),
            SizedBox(height: AppSizes.h16),
            Text(
              _titleKey.tr(),
              textAlign: TextAlign.center,
              style: StylesManager.titleBold(colors.onSurface).copyWith(
                fontSize: AppSizes.sp20,
              ),
            ),
            SizedBox(height: AppSizes.h8),
            Text(
              _subtitleKey.tr(),
              textAlign: TextAlign.center,
              style: StylesManager.subtitleRegular(colors.subtitle).copyWith(
                fontSize: AppSizes.sp14,
                height: 1.5,
              ),
            ),
            SizedBox(height: AppSizes.h24),
            PrimaryButton(
              label: 'login_button'.tr(),
              onPressed: () => _openLogin(context),
            ),
            SizedBox(height: AppSizes.h10),
            SecondaryButton(
              label: 'create_account'.tr(),
              onPressed: () => _openRegister(context),
            ),
            SizedBox(height: AppSizes.h8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(
                'auth_required_cancel'.tr(),
                style: StylesManager.subtitleRegular(colors.subtitle).copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
