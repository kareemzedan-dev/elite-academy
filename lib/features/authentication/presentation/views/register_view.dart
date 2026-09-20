import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/widgets/app_error_sheet.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/navigation/app_routes.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/secondary_button.dart';
import 'package:elite_academy/features/authentication/domain/usecases/register_usecase.dart';
import 'package:elite_academy/features/authentication/domain/validators/auth_validators.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/login_state.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/otp_args.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/register_cubit.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/register_state.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/app_password_field.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/app_phone_field.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/app_text_field.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/auth_checkbox_tile.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/auth_logo.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/auth_scaffold.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/auth_section_divider.dart';
import 'package:elite_academy/features/support/presentation/views/terms_view.dart';

class RegisterView extends StatelessWidget {
  const RegisterView({
    super.key,
    this.asGate = false,
  });

  final bool asGate;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RegisterCubit(
        registerUseCase: context.read<RegisterUseCase>(),
      ),
      child: _RegisterBody(asGate: asGate),
    );
  }
}

class _RegisterBody extends StatelessWidget {
  const _RegisterBody({required this.asGate});

  final bool asGate;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RegisterCubit>();
    final colors = context.appColors;

    return BlocListener<RegisterCubit, RegisterState>(
      listenWhen: (prev, next) =>
          prev.status != next.status && next.status == AuthStatus.error,
      listener: (context, state) {
        if (state.failure == null) return;
        showFailurePopup(context, state.failure!);
      },
      child: AuthScaffold(
        body: Form(
          key: cubit.formKey,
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
                controller: cubit.fullNameController,
                hintText: 'hint_full_name'.tr(),
                showRequiredAsterisk: true,
                textInputAction: TextInputAction.next,
                validator: AuthValidators.fullName,
                prefixIcon: AppAssetIcon.field(
                  AssetsManager.profileIcon,
                  color: colors.onSurface,
                ),
              ),
              SizedBox(height: AppSizes.h12),
              AppTextField(
                controller: cubit.emailController,
                hintText: 'hint_email'.tr(),
                showRequiredAsterisk: true,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: AuthValidators.email,
                prefixIcon: AppAssetIcon.field(
                  AssetsManager.emailIcon,
                  color: colors.onSurface,
                ),
              ),
              SizedBox(height: AppSizes.h12),
              AppPhoneField(
                controller: cubit.phoneController,
                hintText: 'hint_phone'.tr(),
                isOptional: true,
                validator: AuthValidators.phone,
                countryCode: cubit.state.phoneCountryCode,
                onCountryChanged: (country) =>
                    cubit.setPhoneCountryCode(country.dialCode),
              ),
              SizedBox(height: AppSizes.h12),
              AppPasswordField(
                controller: cubit.passwordController,
                hintText: 'hint_password'.tr(),
                validator: AuthValidators.password,
                textInputAction: TextInputAction.next,
              ),
              SizedBox(height: AppSizes.h12),
              AppPasswordField(
                controller: cubit.confirmPasswordController,
                hintText: 'hint_confirm_password'.tr(),
                validator: (value) => AuthValidators.confirmPassword(
                  value,
                  cubit.passwordController.text,
                ),
                textInputAction: TextInputAction.done,
              ),
              SizedBox(height: AppSizes.h16),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: BlocBuilder<RegisterCubit, RegisterState>(
                  buildWhen: (p, n) => p.acceptedTerms != n.acceptedTerms,
                  builder: (context, state) {
                    return AuthCheckboxTile(
                      label: 'agree_terms'.tr(),
                      value: state.acceptedTerms,
                      onChanged: cubit.toggleTerms,
                      labelWidget: Text.rich(
                        TextSpan(
                          style: StylesManager.subtitleRegular(colors.onSurface)
                              .copyWith(fontSize: AppSizes.sp13),
                          children: [
                            TextSpan(text: '${'agree_terms_prefix'.tr()} '),
                            WidgetSpan(
                              alignment: PlaceholderAlignment.baseline,
                              baseline: TextBaseline.alphabetic,
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => const TermsView(),
                                    ),
                                  );
                                },
                                child: Text(
                                  'terms_and_conditions'.tr(),
                                  style: StylesManager.subtitleRegular(
                                    colors.onSurface,
                                  ).copyWith(
                                    fontWeight: FontWeight.w700,
                                    fontSize: AppSizes.sp13,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              BlocBuilder<RegisterCubit, RegisterState>(
                buildWhen: (p, n) => p.termsError != n.termsError,
                builder: (context, state) {
                  if (state.termsError == null) {
                    return const SizedBox.shrink();
                  }
                  return Column(
                    children: [
                      SizedBox(height: AppSizes.h8),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(
                          state.termsError!.tr(),
                          style: StylesManager.subtitleRegular(
                                  ColorsManager.error)
                              .copyWith(fontSize: AppSizes.sp12),
                        ),
                      ),
                    ],
                  );
                },
              ),
              SizedBox(height: AppSizes.h20),
              BlocBuilder<RegisterCubit, RegisterState>(
                buildWhen: (p, n) => p.status != n.status,
                builder: (context, state) {
                  return PrimaryButton(
                    label: 'register_button'.tr(),
                    isLoading: state.isLoading,
                    onPressed: () async {
                      final email = await cubit.submit();
                      if (!context.mounted || email == null) return;
                      final result = await Navigator.of(context).pushNamed(
                        AppRoutes.otpVerification,
                        arguments: OtpVerificationArgs(
                          email: email,
                          flow: OtpFlow.register,
                          asGate: asGate,
                          password: cubit.passwordController.text,
                        ),
                      );
                      if (asGate &&
                          result == true &&
                          context.mounted) {
                        Navigator.of(context).pop(true);
                      }
                    },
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
      ),
    );
  }
}
