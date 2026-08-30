import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failure_message.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/navigation/app_routes.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/features/authentication/domain/usecases/forgot_password_usecase.dart';
import 'package:elite_academy/features/authentication/domain/validators/auth_validators.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/auth_form_states.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/forgot_password_cubit.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/login_state.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/otp_args.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/app_text_field.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/auth_logo.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/auth_scaffold.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/auth_section_divider.dart';

class ForgotPasswordView extends StatelessWidget {
  const ForgotPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ForgotPasswordCubit(
        forgotPasswordUseCase: context.read<ForgotPasswordUseCase>(),
      ),
      child: const _ForgotPasswordBody(),
    );
  }
}

class _ForgotPasswordBody extends StatelessWidget {
  const _ForgotPasswordBody();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ForgotPasswordCubit>();
    final colors = context.appColors;

    return BlocListener<ForgotPasswordCubit, ForgotPasswordState>(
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
        appBarTitle: 'forgot_password_title'.tr(),
        showBackButton: true,
        body: Form(
          key: cubit.formKey,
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
                controller: cubit.emailController,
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
              BlocBuilder<ForgotPasswordCubit, ForgotPasswordState>(
                buildWhen: (p, n) => p.status != n.status,
                builder: (context, state) {
                  return PrimaryButton(
                    label: 'send_verification_code'.tr(),
                    isLoading: state.isLoading,
                    onPressed: () async {
                      final email = await cubit.submit();
                      if (!context.mounted || email == null) return;
                      Navigator.of(context).pushNamed(
                        AppRoutes.otpVerification,
                        arguments: OtpVerificationArgs(
                          email: email,
                          flow: OtpFlow.resetPassword,
                        ),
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
