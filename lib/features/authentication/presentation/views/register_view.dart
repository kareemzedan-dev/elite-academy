import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/navigation/app_routes.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/secondary_button.dart';
import 'package:elite_academy/features/authentication/domain/validators/auth_validators.dart';
import 'package:elite_academy/features/authentication/presentation/view_models/otp_view_model.dart';
import 'package:elite_academy/features/authentication/presentation/view_models/register_view_model.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/app_password_field.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/app_phone_field.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/app_text_field.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/auth_checkbox_tile.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/auth_logo.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/auth_scaffold.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/auth_section_divider.dart';

class RegisterView extends StatelessWidget {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RegisterViewModel(),
      child: const _RegisterBody(),
    );
  }
}

class _RegisterBody extends StatelessWidget {
  const _RegisterBody();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RegisterViewModel>();
    final colors = context.appColors;

    return AuthScaffold(
      body: Form(
        key: vm.formKey,
        child: Column(
          children: [
            const AuthLogo(),
            SizedBox(height: AppSizes.h20),
            Text(
              'register_title'.tr(),
              textAlign: TextAlign.center,
              style: StylesManager.titleBold(colors.onSurface),
            ),
            SizedBox(height: AppSizes.h10),
            Text(
              'register_subtitle'.tr(),
              textAlign: TextAlign.center,
              style: StylesManager.subtitleRegular(colors.subtitle),
            ),
            SizedBox(height: AppSizes.h20),
            const AuthSectionDivider(),
            SizedBox(height: AppSizes.h20),
            AppTextField(
              controller: vm.fullNameController,
              hintText: 'hint_full_name'.tr(),
              showRequiredAsterisk: true,
              textInputAction: TextInputAction.next,
              validator: AuthValidators.fullName,
              suffixIcon: AppAssetIcon.field(
                AssetsManager.profileIcon,
                color: colors.onSurface,
              ),
            ),
            SizedBox(height: AppSizes.h12),
            AppTextField(
              controller: vm.emailController,
              hintText: 'hint_email'.tr(),
              showRequiredAsterisk: true,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: AuthValidators.email,
              suffixIcon: AppAssetIcon.field(
                AssetsManager.emailIcon,
                color: colors.onSurface,
              ),
            ),
            SizedBox(height: AppSizes.h12),
            AppPhoneField(
              controller: vm.phoneController,
              hintText: 'hint_phone'.tr(),
              validator: AuthValidators.phone,
            ),
            SizedBox(height: AppSizes.h12),
            AppPasswordField(
              controller: vm.passwordController,
              hintText: 'hint_password'.tr(),
              validator: AuthValidators.password,
              textInputAction: TextInputAction.next,
            ),
            SizedBox(height: AppSizes.h12),
            AppPasswordField(
              controller: vm.confirmPasswordController,
              hintText: 'hint_confirm_password'.tr(),
              validator: (value) => AuthValidators.confirmPassword(
                value,
                vm.passwordController.text,
              ),
              textInputAction: TextInputAction.done,
            ),
            SizedBox(height: AppSizes.h16),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AuthCheckboxTile(
                label: 'agree_terms'.tr(),
                value: vm.acceptedTerms,
                onChanged: vm.toggleTerms,
                labelWidget: Text.rich(
                  TextSpan(
                    style: StylesManager.subtitleRegular(colors.onSurface)
                        .copyWith(fontSize: AppSizes.sp13),
                    children: [
                      TextSpan(text: '${'agree_terms_prefix'.tr()} '),
                      TextSpan(
                        text: 'terms_and_conditions'.tr(),
                        style: StylesManager.subtitleRegular(colors.onSurface)
                            .copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: AppSizes.sp13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (vm.termsError != null) ...[
              SizedBox(height: AppSizes.h8),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  vm.termsError!.tr(),
                  style: StylesManager.subtitleRegular(ColorsManager.error)
                      .copyWith(fontSize: AppSizes.sp12),
                ),
              ),
            ],
            SizedBox(height: AppSizes.h20),
            PrimaryButton(
              label: 'register_button'.tr(),
              isLoading: vm.isLoading,
              onPressed: () async {
                final email = await vm.submit();
                if (!context.mounted || email == null) return;
                Navigator.of(context).pushNamed(
                  AppRoutes.otpVerification,
                  arguments: OtpVerificationArgs(
                    email: email,
                    flow: OtpFlow.register,
                  ),
                );
              },
            ),
            SizedBox(height: AppSizes.h14),
            SecondaryButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: Text.rich(
                TextSpan(
                  style: StylesManager.subtitleRegular(colors.onSurface),
                  children: [
                    TextSpan(text: '${'have_account_prompt'.tr()} '),
                    TextSpan(
                      text: 'login_button'.tr(),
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
    );
  }
}
