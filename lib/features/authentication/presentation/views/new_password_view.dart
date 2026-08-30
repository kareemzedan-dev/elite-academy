import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failure_message.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/navigation/app_routes.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/features/authentication/domain/usecases/reset_password_usecase.dart';
import 'package:elite_academy/features/authentication/domain/validators/auth_validators.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/auth_form_states.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/login_state.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/new_password_cubit.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/app_password_field.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/auth_scaffold.dart';

class NewPasswordView extends StatelessWidget {
  const NewPasswordView({
    super.key,
    required this.resetToken,
  });

  final String resetToken;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => NewPasswordCubit(
        resetToken: resetToken,
        resetPasswordUseCase: context.read<ResetPasswordUseCase>(),
      ),
      child: const _NewPasswordBody(),
    );
  }
}

class _NewPasswordBody extends StatelessWidget {
  const _NewPasswordBody();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<NewPasswordCubit>();
    final colors = context.appColors;

    return BlocListener<NewPasswordCubit, NewPasswordState>(
      listenWhen: (prev, next) =>
          prev.status != next.status && next.status == AuthStatus.error,
      listener: (context, state) {
        final message = state.failure == null
            ? null
            : failureMessage(state.failure!);
        if (message == null) return;
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      },
      child: AuthScaffold(
        appBarTitle: 'new_password_title'.tr(),
        showBackButton: true,
        body: Form(
          key: cubit.formKey,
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
                controller: cubit.passwordController,
                hintText: 'hint_new_password'.tr(),
                validator: AuthValidators.password,
                textInputAction: TextInputAction.next,
              ),
              SizedBox(height: AppSizes.h14),
              AppPasswordField(
                controller: cubit.confirmPasswordController,
                hintText: 'hint_confirm_new_password'.tr(),
                validator: (value) => AuthValidators.confirmPassword(
                  value,
                  cubit.passwordController.text,
                ),
                textInputAction: TextInputAction.done,
              ),
              SizedBox(height: AppSizes.h28),
              BlocBuilder<NewPasswordCubit, NewPasswordState>(
                buildWhen: (p, n) => p.status != n.status,
                builder: (context, state) {
                  return PrimaryButton(
                    label: 'save_and_login'.tr(),
                    isLoading: state.isLoading,
                    onPressed: () async {
                      final ok = await cubit.submit();
                      if (!context.mounted || !ok) return;
                      Navigator.of(context).pushNamedAndRemoveUntil(
                        AppRoutes.login,
                        (route) => false,
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
