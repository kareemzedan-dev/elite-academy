import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/app_phone_field.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/app_text_field.dart';
import 'package:elite_academy/features/profile/presentation/view_models/edit_profile_view_model.dart';
import 'package:elite_academy/features/profile/presentation/views/change_password_view.dart';
import 'package:elite_academy/features/profile/presentation/widgets/avatar_with_edit.dart';
import 'package:elite_academy/features/profile/presentation/widgets/delete_account_sheet.dart';
import 'package:elite_academy/features/profile/presentation/widgets/profile_list_tile.dart';
import 'package:elite_academy/features/profile/presentation/widgets/profile_section.dart';

class EditProfileView extends StatelessWidget {
  const EditProfileView({super.key});

  static const String routeName = '/edit-profile';

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => EditProfileViewModel(),
      child: const _EditProfileBody(),
    );
  }
}

class _EditProfileBody extends StatelessWidget {
  const _EditProfileBody();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final vm = context.watch<EditProfileViewModel>();

    return FeatureSheetScaffold(
      title: 'edit_profile_title'.tr(),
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
            label: 'edit_profile_save'.tr(),
            isLoading: vm.isSaving,
            onPressed: () async {
              final ok = await vm.save();
              if (!context.mounted || !ok) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('edit_profile_saved'.tr())),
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
            top: AppSizes.h20,
            bottom: AppSizes.h16,
          ),
          children: [
            Center(
              child: AvatarWithEdit(
                imageAsset: vm.user.avatarAsset,
                radius: AppSizes.w(48),
                onEdit: () {},
              ),
            ),
            SizedBox(height: AppSizes.h16),
            Text(
              'edit_profile_account_info'.tr(),
              textAlign: TextAlign.center,
              style: StylesManager.languageLabel(colors.onSurface).copyWith(
                fontSize: AppSizes.sp16,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: AppSizes.h20),
            AppTextField(
              controller: vm.nameController,
              labelText: 'edit_profile_name'.tr(),
              useFloatingLabel: true,
              validator: vm.validateName,
              textInputAction: TextInputAction.next,
              // Screenshot: decorative icons sit on the end (left in RTL).
              suffixIcon: AppAssetIcon.field(
                AssetsManager.profileIcon,
                color: colors.onSurface,
              ),
            ),
            SizedBox(height: AppSizes.h14),
            AppTextField(
              controller: vm.emailController,
              labelText: 'edit_profile_email'.tr(),
              useFloatingLabel: true,
              keyboardType: TextInputType.emailAddress,
              validator: vm.validateEmail,
              textInputAction: TextInputAction.next,
              suffixIcon: AppAssetIcon.field(
                AssetsManager.emailIcon,
                color: colors.onSurface,
              ),
            ),
            SizedBox(height: AppSizes.h14),
            AppPhoneField(
              controller: vm.phoneController,
              hintText: 'edit_profile_phone'.tr(),
              validator: vm.validatePhone,
            ),
            SizedBox(height: AppSizes.h14),
            AppTextField(
              controller: vm.universityController,
              labelText: 'edit_profile_university'.tr(),
              useFloatingLabel: true,
              validator: vm.validateRequired,
              textInputAction: TextInputAction.next,
              suffixIcon: AppAssetIcon.field(
                AssetsManager.universityIcon,
                color: colors.onSurface,
              ),
            ),
            SizedBox(height: AppSizes.h14),
            AppTextField(
              controller: vm.specializationController,
              labelText: 'edit_profile_specialization'.tr(),
              useFloatingLabel: true,
              readOnly: true,
              validator: vm.validateRequired,
              onTap: () {},
              suffixIcon: AppIcon(
                Icons.keyboard_arrow_down_rounded,
                color: colors.onSurface,
                size: AppSizes.iconField,
              ),
            ),
            SizedBox(height: AppSizes.h20),
            ProfileSection(
              muted: true,
              child: Column(
                children: [
                  ProfileListTile(
                    title: 'edit_profile_change_password'.tr(),
                    iconAsset: AssetsManager.lockIcon,
                    showDivider: true,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ChangePasswordView(),
                        ),
                      );
                    },
                  ),
                  ProfileListTile(
                    title: 'edit_profile_delete_account'.tr(),
                    iconAsset: AssetsManager.deleteAccountIcon,
                    titleColor: ColorsManager.error,
                    iconColor: ColorsManager.error,
                    badgeColor: ColorsManager.error.withValues(alpha: 0.12),
                    onTap: () => DeleteAccountSheet.show(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
