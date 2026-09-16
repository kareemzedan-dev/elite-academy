import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/theme/theme_cubit.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/developed_by_link.dart';
import 'package:elite_academy/core/widgets/app_pull_refresh.dart';
import 'package:elite_academy/features/certificate/presentation/views/certificates_view.dart';
import 'package:elite_academy/features/favorites/presentation/views/favorites_view.dart';
import 'package:elite_academy/features/instructor/presentation/views/instructor_analytics_view.dart';
import 'package:elite_academy/features/language/domain/entities/app_language.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/session_cubit.dart';
import 'package:elite_academy/features/authentication/domain/entities/user_entity.dart';
import 'package:elite_academy/features/profile/domain/entities/profile_user.dart';
import 'package:elite_academy/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:elite_academy/features/profile/domain/usecases/update_notification_prefs_usecase.dart';
import 'package:elite_academy/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:elite_academy/features/profile/presentation/cubits/profile_state.dart';
import 'package:elite_academy/features/profile/presentation/views/edit_profile_view.dart';
import 'package:elite_academy/features/profile/presentation/views/referral_view.dart';
import 'package:elite_academy/features/profile/presentation/widgets/language_toggle.dart';
import 'package:elite_academy/features/profile/presentation/widgets/logout_sheet.dart';
import 'package:elite_academy/features/profile/presentation/widgets/profile_header_card.dart';
import 'package:elite_academy/features/profile/presentation/widgets/profile_list_tile.dart';
import 'package:elite_academy/features/profile/presentation/widgets/profile_section.dart';
import 'package:elite_academy/features/support/presentation/views/contact_us_view.dart';
import 'package:elite_academy/features/support/presentation/views/faqs_view.dart';
import 'package:elite_academy/features/support/presentation/views/privacy_view.dart';
import 'package:elite_academy/features/support/presentation/views/terms_view.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileCubit(
        getProfileUseCase: context.read<GetProfileUseCase>(),
        updateNotificationPrefsUseCase:
            context.read<UpdateNotificationPrefsUseCase>(),
        sessionCubit: context.read<SessionCubit>(),
        initialLanguage: AppLanguage.fromCode(context.locale.languageCode),
      )..loadProfile(),
      child: const _ProfileBody(),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody();

  @override
  Widget build(BuildContext context) {
    AppSizes.init(context);
    final colors = context.appColors;
    final cubit = context.read<ProfileCubit>();
    final sheet = context.isDarkMode
        ? colors.sheet
        : ColorsManager.background;

    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        return ColoredBox(
          color: colors.scaffoldBackground,
          child: Column(
            children: [
              SizedBox(height: MediaQuery.paddingOf(context).top + AppSizes.h12),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: sheet,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(AppSizes.r32),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: AppPullRefresh(
                    onRefresh: cubit.refresh,
                    child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsetsDirectional.only(
                      start: AppSizes.p16,
                      end: AppSizes.p16,
                      top: AppSizes.h20,
                      bottom: AppSizes.h24,
                    ),
                    children: [
                      ProfileHeaderCard(
                        user: ProfileUser(
                          nameKey: state.user?.fullName ?? '',
                          emailKey: state.user?.email ?? '',
                          phoneKey: state.user?.phoneNumber ?? '',
                          universityKey: state.user?.university ?? '',
                          specializationKey: state.user?.major ?? '',
                          avatarSrc: state.user?.avatarUrl,
                        ),
                        onEdit: () async {
                          final user = state.user;
                          if (user == null) return;
                          final updated = await Navigator.of(context).push<UserEntity>(
                            MaterialPageRoute<UserEntity>(
                              builder: (_) => EditProfileView(user: user),
                            ),
                          );
                          if (updated == null || !context.mounted) return;
                          cubit.applyUser(updated);
                        },
                      ),
                      SizedBox(height: AppSizes.h16),
                      LanguageToggle(
                        selected: state.language,
                        onChanged: (language) =>
                            cubit.setLanguage(context, language),
                      ),
                      SizedBox(height: AppSizes.h20),
                      ProfileSection(
                        titleKey: 'profile_account_settings',
                        child: Column(
                          children: [
                            ProfileListTile(
                              title: 'profile_favorites'.tr(),
                              iconAsset: AssetsManager.favoritesIcon,
                              showDivider: true,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const FavoritesView(),
                                  ),
                                );
                              },
                            ),
                            ProfileListTile(
                              title: 'profile_my_certificates'.tr(),
                              iconAsset: AssetsManager.awardIcon,
                              showDivider: true,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const CertificatesView(),
                                  ),
                                );
                              },
                            ),
                            if (context
                                    .watch<SessionCubit>()
                                    .state
                                    .user
                                    ?.role ==
                                'instructor')
                              ProfileListTile(
                                title: 'instructor_analytics_title'.tr(),
                                iconAsset: AssetsManager.awardIcon,
                                showDivider: true,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) =>
                                          const InstructorAnalyticsView(),
                                    ),
                                  );
                                },
                              ),
                            ProfileListTile(
                              title: 'profile_referral_code'.tr(),
                              iconAsset: AssetsManager.giftIcon,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const ReferralView(),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: AppSizes.h20),
                      ProfileSection(
                        titleKey: 'profile_preferences',
                        child: Column(
                          children: [
                            ProfileListTile(
                              title: 'profile_order_notifications'.tr(),
                              iconAsset: AssetsManager.notificationBellIcon,
                              showDivider: true,
                              trailing: _ProfileSwitch(
                                value: state.orderNotifications,
                                onChanged: cubit.toggleOrderNotifications,
                              ),
                            ),
                            ProfileListTile(
                              title: 'profile_offers_notifications'.tr(),
                              iconAsset: AssetsManager.notificationBellIcon,
                              showDivider: true,
                              trailing: _ProfileSwitch(
                                value: state.offersNotifications,
                                onChanged: cubit.toggleOffersNotifications,
                              ),
                            ),
                            BlocBuilder<ThemeCubit, ThemeState>(
                              builder: (context, themeState) {
                                return ProfileListTile(
                                  title: 'profile_dark_mode'.tr(),
                                  iconData: themeState.isDark
                                      ? Icons.dark_mode_outlined
                                      : Icons.light_mode_outlined,
                                  trailing: _ProfileSwitch(
                                    value: themeState.isDark,
                                    onChanged: (_) =>
                                        context.read<ThemeCubit>().toggle(),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: AppSizes.h20),
                      ProfileSection(
                        titleKey: 'profile_technical_support',
                        child: Column(
                          children: [
                            ProfileListTile(
                              title: 'profile_faqs'.tr(),
                              iconAsset: AssetsManager.faqQuestionIcon,
                              showDivider: true,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const FaqsView(),
                                  ),
                                );
                              },
                            ),
                            ProfileListTile(
                              title: 'terms_and_conditions'.tr(),
                              iconAsset: AssetsManager.termsDocumentIcon,
                              showDivider: true,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const TermsView(),
                                  ),
                                );
                              },
                            ),
                            ProfileListTile(
                              title: 'profile_privacy_policy'.tr(),
                              iconAsset: AssetsManager.privacyShieldIcon,
                              showDivider: true,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const PrivacyView(),
                                  ),
                                );
                              },
                            ),
                            ProfileListTile(
                              title: 'profile_contact_us'.tr(),
                              iconAsset: AssetsManager.contactMailIcon,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const ContactUsView(),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: AppSizes.h24),
                      SizedBox(
                        width: double.infinity,
                        height: AppSizes.h40,
                        child: OutlinedButton(
                          onPressed: () => LogoutSheet.show(context),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: ColorsManager.error,
                            backgroundColor: context.isDarkMode
                                ? colors.surface
                                : ColorsManager.white,
                            side: BorderSide(
                              color: ColorsManager.error.withValues(alpha: 0.45),
                              width: AppSizes.w(1.2),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppSizes.rFull),
                            ),
                            padding: EdgeInsets.symmetric(horizontal: AppSizes.p16),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Icon first → sits on the start/right of the label in RTL.
                              AppAssetIcon(
                                AssetsManager.logoutIcon,
                                size: AppSizes.sp18,
                                color: ColorsManager.error,
                              ),
                              SizedBox(width: AppSizes.p8),
                              Text(
                                'profile_logout'.tr(),
                                style: StylesManager.buttonLabel(
                                  ColorsManager.error,
                                ).copyWith(fontSize: AppSizes.sp14),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: AppSizes.h20),
                      DevelopedByLink(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSizes.p8,
                            vertical: AppSizes.h4,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'profile_developed_by'.tr(),
                                style: StylesManager.subtitleRegular(
                                  colors.subtitle,
                                ).copyWith(fontSize: AppSizes.sp12),
                              ),
                              SizedBox(width: AppSizes.p8),
                              AppAssetIcon(
                                AssetsManager.biznaLogo,
                                size: AppSizes.w(52),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProfileSwitch extends StatelessWidget {
  const _ProfileSwitch({
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Transform.scale(
      scale: 0.72,
      alignment: AlignmentDirectional.centerEnd,
      child: SizedBox(
        height: AppSizes.h(28),
        child: Switch(
          value: value,
          onChanged: onChanged,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          activeThumbColor: ColorsManager.white,
          activeTrackColor: colors.buttonBackground,
          inactiveThumbColor: ColorsManager.white,
          inactiveTrackColor: colors.handle,
          trackOutlineColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return ColorsManager.transparent;
            }
            return colors.tileBorder;
          }),
        ),
      ),
    );
  }
}
