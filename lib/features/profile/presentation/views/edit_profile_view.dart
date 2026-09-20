import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/auth/auth_prompt_reason.dart';
import 'package:elite_academy/core/auth/auth_required_action.dart';
import 'package:elite_academy/core/widgets/app_error_sheet.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/features/authentication/domain/entities/user_entity.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/session_cubit.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/app_phone_field.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/app_text_field.dart';
import 'package:elite_academy/features/profile/domain/usecases/update_profile_usecase.dart';
import 'package:elite_academy/features/profile/domain/usecases/upload_avatar_usecase.dart';
import 'package:elite_academy/features/profile/presentation/cubits/edit_profile_cubit.dart';
import 'package:elite_academy/features/profile/presentation/views/change_password_view.dart';
import 'package:elite_academy/features/profile/presentation/widgets/avatar_with_edit.dart';
import 'package:elite_academy/features/profile/presentation/widgets/delete_account_sheet.dart';
import 'package:elite_academy/features/profile/presentation/widgets/profile_list_tile.dart';
import 'package:elite_academy/features/profile/presentation/widgets/profile_section.dart';

class EditProfileView extends StatelessWidget {
  const EditProfileView({super.key, required this.user});

  static const String routeName = '/edit-profile';

  final UserEntity user;

  /// Opens edit profile after ensuring a student session (guest sees the auth prompt).
  static Future<void> open(BuildContext context) {
    return AuthRequiredAction.run(
      context,
      reason: AuthPromptReason.profile,
      onAuthenticated: () async {
        final user = context.read<SessionCubit>().state.user;
        if (user == null || !context.mounted) return;
        await Navigator.of(context).push<UserEntity>(
          MaterialPageRoute<UserEntity>(
            builder: (_) => EditProfileView(user: user),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => EditProfileCubit(
        updateProfileUseCase: context.read<UpdateProfileUseCase>(),
        uploadAvatarUseCase: context.read<UploadAvatarUseCase>(),
        sessionCubit: context.read<SessionCubit>(),
        user: user,
      ),
      child: const _EditProfileBody(),
    );
  }
}

class _EditProfileBody extends StatelessWidget {
  const _EditProfileBody();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final cubit = context.read<EditProfileCubit>();

    return BlocListener<EditProfileCubit, EditProfileState>(
      listenWhen: (previous, current) =>
          previous.failure != current.failure ||
          previous.pickErrorKey != current.pickErrorKey,
      listener: (context, state) {
        if (state.pickErrorKey != null) {
          showErrorPopup(context, state.pickErrorKey!);
        }
        final failure = state.failure;
        if (failure != null) {
          showFailurePopup(context, failure);
        }
      },
      child: BlocBuilder<EditProfileCubit, EditProfileState>(
        builder: (context, state) {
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
                  isLoading: state.isSaving,
                  onPressed: state.isSaving || state.isUploadingAvatar
                      ? null
                      : () async {
                          final updated = await cubit.save();
                          if (!context.mounted || updated == null) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('edit_profile_saved'.tr())),
                          );
                          Navigator.of(context).pop(updated);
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
                  top: AppSizes.h20,
                  bottom: AppSizes.h16,
                ),
                children: [
                  Center(
                    child: AvatarWithEdit(
                      name: cubit.user.fullName,
                      imageUrl: cubit.avatarUrl,
                      localFilePath: state.localAvatarPath,
                      radius: AppSizes.w(48),
                      isLoading:
                          state.isPickingAvatar || state.isUploadingAvatar,
                      onEdit: cubit.pickAndUploadAvatar,
                    ),
                  ),
                  SizedBox(height: AppSizes.h16),
                  Text(
                    'edit_profile_account_info'.tr(),
                    textAlign: TextAlign.center,
                    style:
                        StylesManager.languageLabel(colors.onSurface).copyWith(
                      fontSize: AppSizes.sp16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: AppSizes.h20),
                  AppTextField(
                    controller: cubit.nameController,
                    labelText: 'edit_profile_name'.tr(),
                    useFloatingLabel: true,
                    validator: cubit.validateName,
                    textInputAction: TextInputAction.next,
                    prefixIcon: AppAssetIcon.field(
                      AssetsManager.profileIcon,
                      color: colors.onSurface,
                    ),
                  ),
                  SizedBox(height: AppSizes.h14),
                  AppTextField(
                    controller: cubit.emailController,
                    labelText: 'edit_profile_email'.tr(),
                    useFloatingLabel: true,
                    keyboardType: TextInputType.emailAddress,
                    validator: cubit.validateEmail,
                    textInputAction: TextInputAction.next,
                    prefixIcon: AppAssetIcon.field(
                      AssetsManager.emailIcon,
                      color: colors.onSurface,
                    ),
                  ),
                  SizedBox(height: AppSizes.h14),
                  AppPhoneField(
                    controller: cubit.phoneController,
                    hintText: 'edit_profile_phone'.tr(),
                    isOptional: true,
                    validator: cubit.validatePhone,
                    countryCode: cubit.phoneCountryCode,
                    onCountryChanged: (country) =>
                        cubit.phoneCountryCode = country.dialCode,
                  ),
                  SizedBox(height: AppSizes.h14),
                  AppTextField(
                    controller: cubit.universityController,
                    labelText: 'edit_profile_university'.tr(),
                    useFloatingLabel: true,
                    validator: cubit.validateRequired,
                    textInputAction: TextInputAction.next,
                    prefixIcon: AppAssetIcon.field(
                      AssetsManager.universityIcon,
                      color: colors.onSurface,
                    ),
                  ),
                  SizedBox(height: AppSizes.h14),
                  AppTextField(
                    controller: cubit.specializationController,
                    labelText: 'edit_profile_specialization'.tr(),
                    useFloatingLabel: true,
                    validator: cubit.validateRequired,
                    textInputAction: TextInputAction.done,
                    prefixIcon: AppIcon(
                      Icons.school_outlined,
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
                          badgeColor:
                              ColorsManager.error.withValues(alpha: 0.12),
                          onTap: () => DeleteAccountSheet.show(context),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
