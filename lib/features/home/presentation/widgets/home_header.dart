import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/auth/auth_prompt_reason.dart';
import 'package:elite_academy/core/auth/auth_required_action.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/user_avatar.dart';
import 'package:elite_academy/core/auth/session_access.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/session_cubit.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/session_state.dart';
import 'package:elite_academy/features/chat/presentation/chat_navigator.dart';
import 'package:elite_academy/features/notifications/presentation/cubits/unread_notifications_cubit.dart';
import 'package:elite_academy/features/notifications/presentation/views/notifications_view.dart';
import 'package:elite_academy/features/profile/presentation/views/edit_profile_view.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.supportBadge,
    required this.notificationBadge,
  });

  final int supportBadge;
  final int notificationBadge;

  @override
  Widget build(BuildContext context) {
    UnreadNotificationsCubit? unreadCubit;
    try {
      unreadCubit = context.read<UnreadNotificationsCubit>();
    } catch (_) {
      unreadCubit = null;
    }
    if (unreadCubit == null) {
      return _buildHeader(context, notificationBadge);
    }
    return BlocBuilder<UnreadNotificationsCubit, UnreadNotificationsState>(
      bloc: unreadCubit,
      builder: (context, unread) => _buildHeader(context, unread.count),
    );
  }

  Widget _buildHeader(BuildContext context, int badge) {
    return BlocBuilder<SessionCubit, SessionState>(
      builder: (context, session) {
        final name = session.displayName.isNotEmpty
            ? session.displayName
            : (session.canUseStudentApis
                ? (session.user?.email ?? '')
                : 'home_guest_name'.tr());

        return Container(
          width: double.infinity,
          color: ColorsManager.primary,
          padding: EdgeInsetsDirectional.only(
            start: AppSizes.p16,
            end: AppSizes.p16,
            top: AppSizes.p8,
            bottom: AppSizes.p28,
          ),
          child: Row(
            children: [
              Expanded(
                child: Material(
                  color: ColorsManager.transparent,
                  child: InkWell(
                    onTap: () => EditProfileView.open(context),
                    borderRadius: BorderRadius.circular(AppSizes.r12),
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(
                        end: AppSizes.p8,
                        top: AppSizes.p4,
                        bottom: AppSizes.p4,
                      ),
                      child: Row(
                        children: [
                          UserAvatar(
                            name: name,
                            imageUrl: session.avatarUrl,
                            size: AppSizes.w(40),
                            backgroundColor:
                                ColorsManager.white.withValues(alpha: 0.18),
                            foregroundColor: ColorsManager.white,
                          ),
                          SizedBox(width: AppSizes.p12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'home_greeting'.tr(args: [name]),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: StylesManager.languageLabel(
                                    ColorsManager.white,
                                  ).copyWith(fontSize: AppSizes.sp14),
                                ),
                                SizedBox(height: AppSizes.h4),
                                Text(
                                  'home_greeting_subtitle'.tr(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: StylesManager.subtitleRegular(
                                    ColorsManager.white.withValues(alpha: 0.72),
                                  ).copyWith(fontSize: AppSizes.sp12),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              _HeaderAction(
                asset: AssetsManager.chatIcon,
                badge: supportBadge,
                onTap: () => ChatNavigator.openInbox(context),
              ),
              SizedBox(width: AppSizes.p10),
              _HeaderAction(
                asset: AssetsManager.notificationIcon,
                badge: badge,
                onTap: () {
                  AuthRequiredNavigator.push(
                    context,
                    reason: AuthPromptReason.notifications,
                    builder: (_) => const NotificationsView(),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HeaderAction extends StatelessWidget {
  const _HeaderAction({
    required this.asset,
    required this.badge,
    required this.onTap,
  });

  final String asset;
  final int badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: ColorsManager.white.withValues(alpha: 0.1),
          shape: CircleBorder(
            side: BorderSide(
              color: ColorsManager.white.withValues(alpha: 0.35),
              width: AppSizes.w(1),
            ),
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: AppSizes.w40,
              height: AppSizes.w40,
              child: Center(
                child: AppAssetIcon(
                  asset,
                  size: AppSizes.iconAction,
                  color: ColorsManager.white,
                ),
              ),
            ),
          ),
        ),
        if (badge > 0)
          Positioned(
            top: -AppSizes.h(2),
            left: -AppSizes.w(2),
            child: IgnorePointer(
              child: Container(
                constraints: BoxConstraints(
                  minWidth: AppSizes.w(16),
                  minHeight: AppSizes.w(16),
                ),
                padding: EdgeInsets.symmetric(horizontal: AppSizes.p4),
                decoration: const BoxDecoration(
                  color: ColorsManager.error,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '$badge',
                  style: TextStyle(
                    color: ColorsManager.white,
                    fontSize: AppSizes.sp10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
