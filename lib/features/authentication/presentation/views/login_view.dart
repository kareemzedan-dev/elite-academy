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
import 'package:elite_academy/core/widgets/secondary_button.dart';
import 'package:elite_academy/features/authentication/domain/validators/auth_validators.dart';
import 'package:elite_academy/features/authentication/presentation/view_models/login_view_model.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/app_password_field.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/app_text_field.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/auth_checkbox_tile.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/auth_logo.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/auth_scaffold.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/auth_section_divider.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LoginViewModel(),
      child: const _LoginBody(),
    );
  }
}

class _LoginBody extends StatelessWidget {
  const _LoginBody();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<LoginViewModel>();
    final colors = context.appColors;

    return AuthScaffold(
      body: Form(
        key: vm.formKey,
        child: Column(
          children: [
            const AuthLogo(),
            SizedBox(height: AppSizes.h20),
            Text(
              'login_welcome_title'.tr(),
              textAlign: TextAlign.center,
              style: StylesManager.titleBold(colors.onSurface),
            ),
            SizedBox(height: AppSizes.h10),
            Text(
              'login_welcome_subtitle'.tr(),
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
              textInputAction: TextInputAction.next,
              validator: AuthValidators.email,
              autofillHints: const [AutofillHints.email],
              // End side = visual left in RTL (matches Arabic reference).
              suffixIcon: AppAssetIcon.field(
                AssetsManager.emailIcon,
                color: colors.onSurface,
              ),
            ),
            SizedBox(height: AppSizes.h14),
            AppPasswordField(
              controller: vm.passwordController,
              hintText: 'hint_password'.tr(),
              validator: AuthValidators.password,
              textInputAction: TextInputAction.done,
            ),
            SizedBox(height: AppSizes.h14),
            Row(
              children: [
                AuthCheckboxTile(
                  label: 'remember_me'.tr(),
                  value: vm.rememberMe,
                  onChanged: vm.toggleRememberMe,
                ),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed: () {
                        Navigator.of(context)
                            .pushNamed(AppRoutes.forgotPassword);
                      },
                      child: Text(
                        'forgot_password_link'.tr(),
                        style: StylesManager.subtitleRegular(colors.onSurface)
                            .copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: AppSizes.sp13,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSizes.h20),
            PrimaryButton(
              label: 'login_button'.tr(),
              isLoading: vm.isLoading,
              onPressed: () async {
                final ok = await vm.submit();
                if (!context.mounted || !ok) return;
                Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.home,
                  (_) => false,
                );
              },
            ),
            SizedBox(height: AppSizes.h14),
            SecondaryButton(
              onPressed: () {
                Navigator.of(context).pushNamed(AppRoutes.register);
              },
              child: Text.rich(
                TextSpan(
                  style: StylesManager.subtitleRegular(colors.onSurface),
                  children: [
                    TextSpan(text: '${'no_account_prompt'.tr()} '),
                    TextSpan(
                      text: 'create_account'.tr(),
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
            SizedBox(height: AppSizes.h16),
            TextButton(
              onPressed: () {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.home,
                  (_) => false,
                );
              },
              child: Text(
                'continue_as_guest'.tr(),
                style: StylesManager.subtitleRegular(colors.onSurface).copyWith(
                  decoration: TextDecoration.underline,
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
