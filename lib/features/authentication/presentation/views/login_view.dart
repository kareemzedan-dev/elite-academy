import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/widgets/app_error_sheet.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/navigation/app_routes.dart';
import 'package:elite_academy/core/network/token_storage.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/secondary_button.dart';
import 'package:elite_academy/features/authentication/domain/entities/auth_session_entity.dart';
import 'package:elite_academy/features/authentication/domain/usecases/guest_session_usecase.dart';
import 'package:elite_academy/features/authentication/domain/usecases/login_usecase.dart';
import 'package:elite_academy/features/authentication/domain/validators/auth_validators.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/login_cubit.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/login_state.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/session_cubit.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/app_password_field.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/app_text_field.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/auth_checkbox_tile.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/auth_logo.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/auth_scaffold.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/auth_section_divider.dart';

class LoginView extends StatelessWidget {
  const LoginView({
    super.key,
    this.asGate = false,
  });

  /// When true, successful login pops with `true` (auth prompt flow).
  final bool asGate;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginCubit(
        loginUseCase: context.read<LoginUseCase>(),
        tokenStorage: context.read<TokenStorage>(),
      ),
      child: _LoginBody(asGate: asGate),
    );
  }
}

class _LoginBody extends StatelessWidget {
  const _LoginBody({required this.asGate});

  final bool asGate;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<LoginCubit>();
    final colors = context.appColors;

    return BlocListener<LoginCubit, LoginState>(
      listenWhen: (prev, next) =>
          prev.status != next.status && next.status == AuthStatus.error,
      listener: (context, state) {
        if (state.failure == null) return;
        showFailurePopup(context, state.failure!);
      },
      child: AuthScaffold(
        footer: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BlocBuilder<LoginCubit, LoginState>(
              buildWhen: (p, n) => p.status != n.status,
              builder: (context, state) {
                return PrimaryButton(
                  label: 'login_button'.tr(),
                  isLoading: state.isLoading,
                  onPressed: () async {
                    final ok = await cubit.submit();
                    if (!context.mounted || !ok) return;
                    final session = context.read<LoginCubit>().state;
                    final token = context.read<TokenStorage>().token ?? '';
                    await context.read<SessionCubit>().applyAuthenticatedSession(
                          AuthSessionEntity(
                            token: token,
                            user: session.user,
                          ),
                        );
                    if (!context.mounted) return;
                    if (asGate) {
                      Navigator.of(context).pop(true);
                      return;
                    }
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      AppRoutes.home,
                      (_) => false,
                    );
                  },
                );
              },
            ),
            
            if (!asGate) ...[
              SizedBox(height: AppSizes.h24),
              Text.rich(
                TextSpan(
                  style: StylesManager.subtitleRegular(colors.onSurface),
                  children: [
                    TextSpan(text: '${'no_account_prompt'.tr()} '),
                    WidgetSpan(
                      alignment: PlaceholderAlignment.baseline,
                      baseline: TextBaseline.alphabetic,
                      child: GestureDetector(
                        onTap: () {
                          Navigator.of(context).pushNamed(AppRoutes.register);
                        },
                        child: Text(
                          'create_account'.tr(),
                          style: StylesManager.subtitleRegular(
                            colors.onSurface,
                          ).copyWith(
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppSizes.h24),
              SecondaryButton(
                label: 'continue_as_guest'.tr(),
                onPressed: () async {
                  final guest = context.read<GuestSessionUseCase>();
                  await guest();
                  if (!context.mounted) return;
                  context.read<SessionCubit>().setGuest();
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    AppRoutes.home,
                    (_) => false,
                  );
                },
              ),
            ],
          ],
        ),
        body: Form(
          key: cubit.formKey,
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
                controller: cubit.emailController,
                hintText: 'hint_email'.tr(),
                showRequiredAsterisk: true,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: AuthValidators.email,
                autofillHints: const [AutofillHints.email],
                prefixIcon: AppAssetIcon.field(
                  AssetsManager.emailIcon,
                  color: colors.onSurface,
                ),
              ),
              SizedBox(height: AppSizes.h14),
              AppPasswordField(
                controller: cubit.passwordController,
                hintText: 'hint_password'.tr(),
                validator: AuthValidators.password,
                textInputAction: TextInputAction.done,
              ),
              SizedBox(height: AppSizes.h14),
              Row(
                children: [
                  BlocBuilder<LoginCubit, LoginState>(
                    buildWhen: (p, n) => p.rememberMe != n.rememberMe,
                    builder: (context, state) {
                      return AuthCheckboxTile(
                        label: 'remember_me'.tr(),
                        value: state.rememberMe,
                        onChanged: cubit.toggleRememberMe,
                      );
                    },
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
                          style:
                              StylesManager.subtitleRegular(colors.onSurface)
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
            ],
          ),
        ),
      ),
    );
  }
}
