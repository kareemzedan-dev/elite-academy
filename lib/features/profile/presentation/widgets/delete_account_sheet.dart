import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:elite_academy/core/navigation/app_routes.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/app_password_field.dart';
import 'package:elite_academy/features/profile/presentation/view_models/delete_account_view_model.dart';
import 'package:elite_academy/features/profile/presentation/widgets/profile_confirm_sheet.dart';

class DeleteAccountSheet extends StatelessWidget {
  const DeleteAccountSheet({super.key});

  static Future<void> show(BuildContext context) {
    return ProfileConfirmSheet.show(
      context,
      sheet: ChangeNotifierProvider(
        create: (_) => DeleteAccountViewModel(),
        child: const DeleteAccountSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DeleteAccountViewModel>();

    return Form(
      key: vm.formKey,
      child: ProfileConfirmSheet(
        illustrationAsset: AssetsManager.deleteAccountIllustration,
        titleKey: 'edit_profile_delete_account',
        subtitleKey: 'delete_account_instruction',
        primaryLabelKey: 'profile_go_back',
        secondaryLabelKey: 'delete_account_confirm',
        secondaryForeground: ColorsManager.error,
        secondaryIcon: AppAssetIcon(
          AssetsManager.deleteAccountIcon,
          size: AppSizes.sp16,
          color: ColorsManager.error,
        ),
        onPrimary: () => Navigator.of(context).pop(),
        onSecondary: () async {
          final ok = await vm.submit();
          if (!context.mounted || !ok) return;
          Navigator.of(context).pop();
          Navigator.of(context).pushNamedAndRemoveUntil(
            AppRoutes.login,
            (_) => false,
          );
        },
        child: AppPasswordField(
          controller: vm.passwordController,
          hintText: 'hint_password'.tr(),
          validator: vm.validatePassword,
          textInputAction: TextInputAction.done,
        ),
      ),
    );
  }
}
