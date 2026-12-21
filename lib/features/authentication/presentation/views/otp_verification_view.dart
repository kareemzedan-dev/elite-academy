import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/widgets/app_error_sheet.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/navigation/app_routes.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/secondary_button.dart';
import 'package:elite_academy/features/authentication/domain/entities/auth_session_entity.dart';
import 'package:elite_academy/core/network/token_storage.dart';
import 'package:elite_academy/features/authentication/domain/usecases/login_usecase.dart';
import 'package:elite_academy/features/authentication/domain/usecases/resend_otp_usecase.dart';
import 'package:elite_academy/features/authentication/domain/usecases/verify_otp_usecase.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/auth_form_states.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/login_state.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/otp_args.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/otp_cubit.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/session_cubit.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/auth_scaffold.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/auth_success_sheet.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/email_edit_chip.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/otp_input.dart';

class OtpVerificationView extends StatelessWidget {
  const OtpVerificationView({super.key, required this.args});

  final OtpVerificationArgs args;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => OtpCubit(
        email: args.email,
        flow: args.flow,
        verifyOtpUseCase: context.read<VerifyOtpUseCase>(),
        resendOtpUseCase: context.read<ResendOtpUseCase>(),
        loginUseCase: context.read<LoginUseCase>(),
        tokenStorage: context.read<TokenStorage>(),
        password: args.password,
      ),
      child: _OtpBody(asGate: args.asGate),
    );
  }
}

class _OtpBody extends StatelessWidget {
  const _OtpBody({required this.asGate});

  final bool asGate;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OtpCubit>();
    final colors = context.appColors;

    return BlocListener<OtpCubit, OtpState>(
      listenWhen: (prev, next) =>
          prev.status != next.status && next.status == AuthStatus.error,
      listener: (context, state) {
        if (state.failure == null) return;
        showFailurePopup(context, state.failure!);
      },
      child: AuthScaffold(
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
              style: StylesManager.subtitleRegular(
                colors.onSurface,
              ).copyWith(fontSize: AppSizes.sp14, height: 1.5),
            ),
            SizedBox(height: AppSizes.h16),
            BlocBuilder<OtpCubit, OtpState>(
              buildWhen: (p, n) => p.email != n.email,
              builder: (context, state) {
                return EmailEditChip(
                  email: state.email.isEmpty ? 'user@email.com' : state.email,
                  onEdit: () => Navigator.of(context).maybePop(),
                );
              },
            ),
            SizedBox(height: AppSizes.h28),
            Text(
              'enter_code_label'.tr(),
              textAlign: TextAlign.center,
              style: StylesManager.subtitleRegular(
                colors.onSurface,
              ).copyWith(fontWeight: FontWeight.w700, fontSize: AppSizes.sp15),
            ),
            SizedBox(height: AppSizes.h14),
            OtpInput(
              length: 6,
              onChanged: cubit.onCodeChanged,
              onCompleted: cubit.onCodeChanged,
            ),
            SizedBox(height: AppSizes.h28),
            BlocBuilder<OtpCubit, OtpState>(
              buildWhen: (p, n) => p.status != n.status,
              builder: (context, state) {
                return PrimaryButton(
                  label: 'continue_button'.tr(),
                  showForwardIcon: true,
                  isLoading: state.isLoading,
                  onPressed: () async {
                    final ok = await cubit.submit();
                    if (!context.mounted || !ok) return;
                    final current = context.read<OtpCubit>().state;
                    if (current.flow == OtpFlow.register) {
                      final token = context.read<TokenStorage>().token ?? '';
                      if (token.isEmpty ||
                          context.read<TokenStorage>().isGuest) {
                        return;
                      }
                      await context
                          .read<SessionCubit>()
                          .applyAuthenticatedSession(
                            AuthSessionEntity(token: token, user: current.user),
                          );
                      if (!context.mounted) return;
                      if (asGate) {
                        Navigator.of(context).pop(true);
                        return;
                      }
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
                      final resetToken = current.resetToken?.trim() ?? '';
                      if (resetToken.isEmpty) return;
                      Navigator.of(context).pushNamed(
                        AppRoutes.newPassword,
                        arguments: NewPasswordArgs(resetToken: resetToken),
                      );
                    }
                  },
                );
              },
            ),
            SizedBox(height: AppSizes.h14),
            BlocBuilder<OtpCubit, OtpState>(
              buildWhen: (p, n) =>
                  p.canResend != n.canResend ||
                  p.secondsRemaining != n.secondsRemaining,
              builder: (context, state) {
                return SecondaryButton(
                  onPressed: state.canResend ? () => cubit.resend() : null,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // In RTL, first child sits on the right (matches reference icon side).
                      AppIcon(
                        Icons.refresh,
                        size: AppSizes.sp18,
                        color: colors.onSurface,
                      ),
                      if (!state.canResend) ...[
                        SizedBox(width: AppSizes.p4),
                        Text(
                          '${state.secondsRemaining}s',
                          style: StylesManager.subtitleRegular(
                            colors.subtitle,
                          ).copyWith(fontSize: AppSizes.sp12),
                        ),
                      ],
                      SizedBox(width: AppSizes.p8),
                      Flexible(
                        child: Text.rich(
                          TextSpan(
                            style: StylesManager.subtitleRegular(
                              colors.onSurface,
                            ),
                            children: [
                              TextSpan(text: '${'otp_not_received'.tr()} '),
                              TextSpan(
                                text: 'otp_resend'.tr(),
                                style:
                                    StylesManager.subtitleRegular(
                                      colors.onSurface,
                                    ).copyWith(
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
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
