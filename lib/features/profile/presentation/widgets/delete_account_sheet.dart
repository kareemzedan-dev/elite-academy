import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/navigation/app_routes.dart';
import 'package:elite_academy/core/network/token_storage.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/session_cubit.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/app_password_field.dart';
import 'package:elite_academy/features/profile/domain/usecases/delete_account_usecase.dart';
import 'package:elite_academy/features/profile/presentation/cubits/delete_account_cubit.dart';
import 'package:elite_academy/features/profile/presentation/widgets/profile_confirm_sheet.dart';

class DeleteAccountSheet extends StatelessWidget {
  const DeleteAccountSheet({super.key});

  static Future<void> show(BuildContext context) {
    return ProfileConfirmSheet.show(
      context,
      sheet: BlocProvider(
        create: (_) => DeleteAccountCubit(
          deleteAccountUseCase: context.read<DeleteAccountUseCase>(),
          tokenStorage: context.read<TokenStorage>(),
        ),
        child: const DeleteAccountSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DeleteAccountCubit>();

    return BlocBuilder<DeleteAccountCubit, DeleteAccountState>(
      builder: (context, state) {
        return Form(
          key: cubit.formKey,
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
              final ok = await cubit.submit();
              if (!context.mounted || !ok) return;
              context.read<SessionCubit>().clear();
              Navigator.of(context).pop();
              Navigator.of(context).pushNamedAndRemoveUntil(
                AppRoutes.login,
                (_) => false,
              );
            },
            child: AppPasswordField(
              controller: cubit.passwordController,
              hintText: 'hint_password'.tr(),
              validator: cubit.validatePassword,
              textInputAction: TextInputAction.done,
            ),
          ),
        );
      },
    );
  }
}
