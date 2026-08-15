import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/navigation/app_routes.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/features/authentication/domain/validators/auth_validators.dart';
import 'package:elite_academy/features/authentication/presentation/view_models/forgot_password_view_model.dart';
import 'package:elite_academy/features/authentication/presentation/view_models/otp_view_model.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/app_text_field.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/auth_logo.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/auth_scaffold.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/auth_section_divider.dart';

class ForgotPasswordView extends StatelessWidget {
  const ForgotPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ForgotPasswordViewModel(),
      child: const _ForgotPasswordBody(),
    );
  }
}

class _ForgotPasswordBody extends StatelessWidget {
  const _ForgotPasswordBody();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ForgotPasswordViewModel>();
    final colors = context.appColors;

    return AuthScaffold(
      appBarTitle: 'forgot_password_title'.tr(),
      showBackButton: true,
      body: Form(
        key: vm.formKey,
        child: Column(
          children: [
            const AuthLogo(),
            SizedBox(height: AppSizes.h20),
            Text(
              'recover_password_title'.tr(),
              textAlign: TextAlign.center,
              style: StylesManager.titleBold(colors.onSurface),
            ),
            SizedBox(height: AppSizes.h12),
            Text(
              'recover_password_subtitle'.tr(),
              textAlign: TextAlign.center,
              style: StylesManager.subtitleRegular(colors.subtitle),
            ),
            SizedBox(height: AppSizes.h20),
            const AuthSectionDivider(),
            SizedBox(height: AppSizes.h20),
            AppTextField(
              controller: vm.emailController,
              hintText: 'hint_email'.tr(),
              showRequiredAsterisk: true,
              keyboardType: TextInputType.emailAddress,
              validator: AuthValidators.email,
              suffixIcon: AppAssetIcon.field(
                AssetsManager.emailIcon,
                color: colors.onSurface,
              ),
            ),
            SizedBox(height: AppSizes.h28),
            PrimaryButton(
              label: 'send_verification_code'.tr(),
              isLoading: vm.isLoading,
              onPressed: () async {
                final email = await vm.submit();
                if (!context.mounted || email == null) return;
                Navigator.of(context).pushNamed(
                  AppRoutes.otpVerification,
                  arguments: OtpVerificationArgs(
                    email: email,
                    flow: OtpFlow.resetPassword,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
