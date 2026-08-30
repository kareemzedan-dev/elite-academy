import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failure_message.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/app_password_field.dart';
import 'package:elite_academy/features/profile/domain/usecases/change_password_usecase.dart';
import 'package:elite_academy/features/profile/presentation/cubits/change_password_cubit.dart';

class ChangePasswordView extends StatelessWidget {
  const ChangePasswordView({super.key});

  static const String routeName = '/change-password';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ChangePasswordCubit(
        changePasswordUseCase: context.read<ChangePasswordUseCase>(),
      ),
      child: const _ChangePasswordBody(),
    );
  }
}

class _ChangePasswordBody extends StatelessWidget {
  const _ChangePasswordBody();

  static String _passwordFailureMessage(Failure failure) {
    if (_isIncorrectCurrentPassword(failure)) {
      return 'change_password_incorrect_current'.tr();
    }
    return failureMessage(failure);
  }

  static bool _isIncorrectCurrentPassword(Failure failure) {
    if (failure is ValidationFailure) {
      final field = failure.errorFor('currentPassword') ??
          failure.errorFor('current_password');
      if (field != null && field.trim().isNotEmpty) return true;
    }
    final message = failure.message.toLowerCase();
    return message.contains('current password') ||
        (message.contains('incorrect') && message.contains('password')) ||
        message.contains('wrong password') ||
        message.contains('كلمة المرور الحالية');
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ChangePasswordCubit>();

    return BlocBuilder<ChangePasswordCubit, ChangePasswordState>(
      builder: (context, state) {
        return FeatureSheetScaffold(
          title: 'change_password_title'.tr(),
          backStyle: FeatureBackStyle.navy,
          footer: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: AppSizes.p20,
                end: AppSizes.p20,
                bottom: AppSizes.h16,
                top: AppSizes.h8,
              ),
              child: PrimaryButton(
                label: 'change_password_submit'.tr(),
                isLoading: state.isLoading,
                onPressed: state.isLoading
                    ? null
                    : () async {
                        final ok = await cubit.submit();
                        if (!context.mounted) return;
                        if (!ok) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('change_password_success'.tr()),
                          ),
                        );
                        Navigator.of(context).maybePop();
                      },
              ),
            ),
          ),
          body: Form(
            key: cubit.formKey,
            child: ListView(
              padding: EdgeInsetsDirectional.only(
                start: AppSizes.p20,
                end: AppSizes.p20,
                top: AppSizes.h28,
                bottom: AppSizes.h16,
              ),
              children: [
                AppPasswordField(
                  controller: cubit.currentPasswordController,
                  hintText: 'change_password_current'.tr(),
                  validator: cubit.validateCurrent,
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(height: AppSizes.h14),
                AppPasswordField(
                  controller: cubit.newPasswordController,
                  hintText: 'hint_new_password'.tr(),
                  validator: cubit.validateNew,
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(height: AppSizes.h14),
                AppPasswordField(
                  controller: cubit.confirmPasswordController,
                  hintText: 'hint_confirm_new_password'.tr(),
                  validator: cubit.validateConfirm,
                  textInputAction: TextInputAction.done,
                ),
                if (state.failure != null) ...[
                  SizedBox(height: AppSizes.h16),
                  Text(
                    _passwordFailureMessage(state.failure!),
                    textAlign: TextAlign.start,
                    style: StylesManager.subtitleRegular(ColorsManager.error)
                        .copyWith(fontSize: AppSizes.sp13, height: 1.4),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
