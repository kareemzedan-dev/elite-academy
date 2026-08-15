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
import 'package:elite_academy/features/authentication/domain/validators/auth_validators.dart';
import 'package:elite_academy/features/authentication/presentation/view_models/new_password_view_model.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/app_password_field.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/auth_scaffold.dart';

class NewPasswordView extends StatelessWidget {
  const NewPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => NewPasswordViewModel(),
      child: const _NewPasswordBody(),
    );
  }
}

class _NewPasswordBody extends StatelessWidget {
  const _NewPasswordBody();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NewPasswordViewModel>();
    final colors = context.appColors;

    return AuthScaffold(
      appBarTitle: 'new_password_title'.tr(),
      showBackButton: true,
      body: Form(
        key: vm.formKey,
        child: Column(
          children: [
            Container(
              width: AppSizes.w(88),
              height: AppSizes.w(88),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ColorsManager.otpActiveFill,
                border: Border.all(color: ColorsManager.otpActiveBorder),
              ),
              child: AppAssetIcon.feature(
                AssetsManager.passwordIcon,
                color: colors.accent,
              ),
            ),
            SizedBox(height: AppSizes.h20),
            Text(
              'new_password_subtitle'.tr(),
              textAlign: TextAlign.center,
              style: StylesManager.subtitleRegular(colors.onSurface)
                  .copyWith(fontWeight: FontWeight.w600),
            ),
            SizedBox(height: AppSizes.h28),
            AppPasswordField(
              controller: vm.passwordController,
              hintText: 'hint_new_password'.tr(),
              validator: AuthValidators.password,
              textInputAction: TextInputAction.next,
            ),
            SizedBox(height: AppSizes.h14),
            AppPasswordField(
              controller: vm.confirmPasswordController,
              hintText: 'hint_confirm_new_password'.tr(),
              validator: (value) => AuthValidators.confirmPassword(
                value,
                vm.passwordController.text,
              ),
              textInputAction: TextInputAction.done,
            ),
            SizedBox(height: AppSizes.h28),
            PrimaryButton(
              label: 'save_and_login'.tr(),
              isLoading: vm.isLoading,
              onPressed: () async {
                final ok = await vm.submit();
                if (!context.mounted || !ok) return;
                Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.login,
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
