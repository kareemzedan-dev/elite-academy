import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/app_password_field.dart';
import 'package:elite_academy/features/profile/presentation/view_models/change_password_view_model.dart';

class ChangePasswordView extends StatelessWidget {
  const ChangePasswordView({super.key});

  static const String routeName = '/change-password';

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ChangePasswordViewModel(),
      child: const _ChangePasswordBody(),
    );
  }
}

class _ChangePasswordBody extends StatelessWidget {
  const _ChangePasswordBody();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ChangePasswordViewModel>();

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
            isLoading: vm.isLoading,
            onPressed: () async {
              final ok = await vm.submit();
              if (!context.mounted || !ok) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('change_password_success'.tr())),
              );
              Navigator.of(context).maybePop();
            },
          ),
        ),
      ),
      body: Form(
        key: vm.formKey,
        child: ListView(
          padding: EdgeInsetsDirectional.only(
            start: AppSizes.p20,
            end: AppSizes.p20,
            top: AppSizes.h28,
            bottom: AppSizes.h16,
          ),
          children: [
            AppPasswordField(
              controller: vm.currentPasswordController,
              hintText: 'change_password_current'.tr(),
              validator: vm.validateCurrent,
              textInputAction: TextInputAction.next,
            ),
            SizedBox(height: AppSizes.h14),
            AppPasswordField(
              controller: vm.newPasswordController,
              hintText: 'hint_new_password'.tr(),
              validator: vm.validateNew,
              textInputAction: TextInputAction.next,
            ),
            SizedBox(height: AppSizes.h14),
            AppPasswordField(
              controller: vm.confirmPasswordController,
              hintText: 'hint_confirm_new_password'.tr(),
              validator: vm.validateConfirm,
              textInputAction: TextInputAction.done,
            ),
          ],
        ),
      ),
    );
  }
}
