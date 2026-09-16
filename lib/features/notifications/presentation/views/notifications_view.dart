import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failure_message.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';
import 'package:elite_academy/core/widgets/app_pull_refresh.dart';
import 'package:elite_academy/core/widgets/shimmer/shimmer_skeletons.dart';
import 'package:elite_academy/features/notifications/domain/entities/notification_item.dart';
import 'package:elite_academy/features/notifications/domain/usecases/get_notifications_usecase.dart';
import 'package:elite_academy/features/notifications/domain/usecases/mark_all_notifications_read_usecase.dart';
import 'package:elite_academy/features/notifications/domain/usecases/mark_notification_read_usecase.dart';
import 'package:elite_academy/features/notifications/data/services/push_notification_service.dart';
import 'package:elite_academy/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:elite_academy/features/notifications/presentation/cubits/notifications_cubit.dart';
import 'package:elite_academy/features/notifications/presentation/cubits/unread_notifications_cubit.dart';
import 'package:elite_academy/features/notifications/presentation/notification_router.dart';
import 'package:elite_academy/features/notifications/presentation/widgets/notification_filter_chips.dart';
import 'package:elite_academy/features/notifications/presentation/widgets/notification_list_tile.dart';
import 'package:elite_academy/features/notifications/presentation/widgets/notifications_empty_state.dart';

class NotificationsView extends StatelessWidget {
  const NotificationsView({super.key});

  static const String routeName = '/notifications';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NotificationsCubit(
        getNotificationsUseCase: context.read<GetNotificationsUseCase>(),
        markNotificationReadUseCase:
            context.read<MarkNotificationReadUseCase>(),
        markAllNotificationsReadUseCase:
            context.read<MarkAllNotificationsReadUseCase>(),
        notificationsRepository: context.read<NotificationsRepository>(),
        pushNotificationService: context.read<PushNotificationService>(),
        unreadNotificationsCubit: _unreadCubitOrNull(context),
      )..load(),
      child: const _NotificationsBody(),
    );
  }

  static UnreadNotificationsCubit? _unreadCubitOrNull(BuildContext context) {
    try {
      return context.read<UnreadNotificationsCubit>();
    } catch (_) {
      return null;
    }
  }
}

class _NotificationsBody extends StatelessWidget {
  const _NotificationsBody();

  @override
  Widget build(BuildContext context) {
    AppSizes.init(context);
    final colors = context.appColors;
    final cubit = context.read<NotificationsCubit>();

    return BlocBuilder<NotificationsCubit, NotificationsState>(
      builder: (context, state) {
        final items = state.filteredItems;

        return Scaffold(
          backgroundColor: colors.scaffoldBackground,
          body: Column(
            children: [
              ColoredBox(
                color: colors.scaffoldBackground,
                child: SafeArea(
                  bottom: false,
                  child: SizedBox(
                    height: AppSizes.h(56),
                    width: double.infinity,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: AppSizes.p16),
                      child: Row(
                        children: [
                          _NotificationsBackButton(
                            onPressed: () => Navigator.of(context).maybePop(),
                          ),
                          Expanded(
                            child: Text(
                              context.tr('notifications_title'),
                              textAlign: TextAlign.center,
                              style: StylesManager.titleBold(
                                ColorsManager.white,
                              ).copyWith(fontSize: AppSizes.sp18),
                            ),
                          ),
                          TextButton(
                            onPressed: cubit.markAllAsRead,
                            child: Text(
                              context.tr('notifications_mark_all'),
                              style: StylesManager.subtitleRegular(
                                ColorsManager.white,
                              ).copyWith(fontSize: AppSizes.sp12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: colors.sheet,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(AppSizes.r32),
                    ),
                  ),
                  child: Column(
                    children: [
                      SizedBox(height: AppSizes.h16),
                      NotificationFilterChips(
                        selected: state.selectedCategory,
                        onSelected: cubit.selectCategory,
                      ),
                      SizedBox(height: AppSizes.h8),
                      Expanded(child: _buildBody(context, state, items)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    NotificationsState state,
    List<NotificationItem> items,
  ) {
    if (state.isLoading) {
      return const NotificationsListShimmer();
    }
    if (state.hasError) {
      return AppPullRefresh.fill(
        onRefresh: () => context.read<NotificationsCubit>().refresh(),
        child: Center(
        child: Padding(
          padding: EdgeInsets.all(AppSizes.p24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                failureMessage(state.failure!),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppSizes.h12),
              TextButton(
                onPressed: () => context.read<NotificationsCubit>().load(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        ),
      );
    }
    if (state.isEmpty) {
      return AppPullRefresh.fill(
        onRefresh: () => context.read<NotificationsCubit>().refresh(),
        child: const NotificationsEmptyState(),
      );
    }

    return AppPullRefresh(
      onRefresh: () => context.read<NotificationsCubit>().refresh(),
      child: ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(
        top: AppSizes.h8,
        bottom: AppSizes.h24,
      ),
      itemCount: items.length + (state.isLoadingMore ? 1 : 0),
      separatorBuilder: (context, index) => Divider(
        height: 1,
        thickness: 1,
        indent: AppSizes.p16,
        endIndent: AppSizes.p16,
        color: context.appColors.divider.withValues(alpha: 0.6),
      ),
      itemBuilder: (context, index) {
        if (state.isLoadingMore && index == items.length) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }
        if (index >= items.length - 3) {
          context.read<NotificationsCubit>().loadMore();
        }
        final item = items[index];
        return GestureDetector(
          onTap: () async {
            if (item.isUnread) {
              await context.read<NotificationsCubit>().markAsRead(item.id);
            }
            if (!context.mounted) return;
            await NotificationRouter.open(context, item);
          },
          child: NotificationListTile(item: item),
        );
      },
    ),
    );
  }
}

class _NotificationsBackButton extends StatelessWidget {
  const _NotificationsBackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Material(
      color: isDark
          ? colors.surface
          : colors.buttonBackground.withValues(alpha: 0.9),
      shape: CircleBorder(
        side: BorderSide(
          color: ColorsManager.white.withValues(alpha: 0.35),
          width: AppSizes.w(1),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          width: AppSizes.w40,
          height: AppSizes.w40,
          child: AppBackIcon(
            color: isDark ? colors.onSurface : ColorsManager.white,
            size: AppSizes.sp22,
          ),
        ),
      ),
    );
  }
}
