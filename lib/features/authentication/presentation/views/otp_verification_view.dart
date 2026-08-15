import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/navigation/app_routes.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/secondary_button.dart';
import 'package:elite_academy/features/authentication/presentation/view_models/otp_view_model.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/auth_scaffold.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/auth_success_sheet.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/email_edit_chip.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/otp_input.dart';

class OtpVerificationView extends StatelessWidget {
  const OtpVerificationView({
    super.key,
    required this.args,
  });

  final OtpVerificationArgs args;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => OtpViewModel(email: args.email, flow: args.flow),
      child: const _OtpBody(),
    );
  }
}

class _OtpBody extends StatelessWidget {
  const _OtpBody();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OtpViewModel>();
    final colors = context.appColors;

    return AuthScaffold(
      appBarTitle: 'verify_email_title'.tr(),
      showBackButton: true,
      showBottomDecoration: true,
      body: Column(
        children: [
          Image.asset(
            AssetsManager.emailIllustration,
            width: AppSizes.w(120),
            height: AppSizes.w(120),
            fit: BoxFit.contain,
            matchTextDirection: false,
          ),
          SizedBox(height: AppSizes.h20),
          Text(
            'otp_instruction'.tr(),
            textAlign: TextAlign.center,
            style: StylesManager.subtitleRegular(colors.onSurface).copyWith(
              fontSize: AppSizes.sp14,
              height: 1.5,
            ),
          ),
          SizedBox(height: AppSizes.h16),
          EmailEditChip(
            email: vm.email.isEmpty ? 'user@email.com' : vm.email,
            onEdit: () => Navigator.of(context).maybePop(),
          ),
          SizedBox(height: AppSizes.h28),
          Text(
            'enter_code_label'.tr(),
            textAlign: TextAlign.center,
            style: StylesManager.subtitleRegular(colors.onSurface).copyWith(
              fontWeight: FontWeight.w700,
              fontSize: AppSizes.sp15,
            ),
          ),
          SizedBox(height: AppSizes.h14),
          OtpInput(
            length: 6,
            onChanged: vm.onCodeChanged,
            onCompleted: vm.onCodeChanged,
          ),
          SizedBox(height: AppSizes.h28),
          PrimaryButton(
            label: 'continue_button'.tr(),
            showForwardIcon: true,
            isLoading: vm.isLoading,
            onPressed: () async {
              final ok = await vm.submit();
              if (!context.mounted || !ok) return;
              if (vm.flow == OtpFlow.register) {
                await AuthSuccessSheet.show(
                  context,
                  title: 'account_created_title'.tr(),
                  subtitle: 'account_created_subtitle'.tr(),
                  buttonLabel: 'go_to_home'.tr(),
                  onPrimaryPressed: () {
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      AppRoutes.home,
                      (_) => false,
                    );
                  },
                );
              } else {
                Navigator.of(context).pushNamed(AppRoutes.newPassword);
              }
            },
          ),
          SizedBox(height: AppSizes.h14),
          SecondaryButton(
            onPressed: vm.canResend ? () => vm.resend() : null,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // In RTL, first child sits on the right (matches reference icon side).
                AppIcon(
                  Icons.refresh,
                  size: AppSizes.sp18,
                  color: colors.onSurface,
                ),
                if (!vm.canResend) ...[
                  SizedBox(width: AppSizes.p4),
                  Text(
                    '${vm.secondsRemaining}s',
                    style: StylesManager.subtitleRegular(colors.subtitle)
                        .copyWith(fontSize: AppSizes.sp12),
                  ),
                ],
                SizedBox(width: AppSizes.p8),
                Flexible(
                  child: Text.rich(
                    TextSpan(
                      style: StylesManager.subtitleRegular(colors.onSurface),
                      children: [
                        TextSpan(text: '${'otp_not_received'.tr()} '),
                        TextSpan(
                          text: 'otp_resend'.tr(),
                          style: StylesManager.subtitleRegular(colors.onSurface)
                              .copyWith(
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
