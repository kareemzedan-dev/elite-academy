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
import 'package:elite_academy/features/chat/domain/entities/chat_conversation.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_thread_target.dart';
import 'package:elite_academy/features/chat/domain/repositories/chat_repository.dart';
import 'package:elite_academy/features/chat/domain/usecases/get_chat_inbox_usecase.dart';
import 'package:elite_academy/features/chat/presentation/chat_navigator.dart';
import 'package:elite_academy/features/chat/presentation/cubits/chat_inbox_cubit.dart';
import 'package:elite_academy/features/chat/presentation/widgets/chat_conversation_tile.dart';

class ChatInboxView extends StatelessWidget {
  const ChatInboxView({super.key});

  static const String routeName = '/chat';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ChatInboxCubit(
        getChatInboxUseCase: context.read<GetChatInboxUseCase>(),
        chatRepository: context.read<ChatRepository>(),
      )..load(),
      child: const _ChatInboxBody(),
    );
  }
}

class _ChatInboxBody extends StatelessWidget {
  const _ChatInboxBody();

  @override
  Widget build(BuildContext context) {
    AppSizes.init(context);
    final colors = context.appColors;
    final cubit = context.read<ChatInboxCubit>();

    return BlocBuilder<ChatInboxCubit, ChatInboxState>(
      builder: (context, state) {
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
                          _InboxBackButton(
                            onPressed: () => Navigator.of(context).maybePop(),
                          ),
                          Expanded(
                            child: Text(
                              context.tr('chat_inbox_title'),
                              textAlign: TextAlign.center,
                              style: StylesManager.titleBold(
                                ColorsManager.white,
                              ).copyWith(fontSize: AppSizes.sp18),
                            ),
                          ),
                          SizedBox(width: AppSizes.w40),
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
                      _InboxTabs(
                        selected: state.tab,
                        onSelected: cubit.selectTab,
                        supportUnread:
                            state.inbox.support?.studentUnreadCount ?? 0,
                        serviceUnread: state.inbox.service.fold<int>(
                          0,
                          (sum, c) => sum + c.studentUnreadCount,
                        ),
                        instructorUnread: state.inbox.instructor.fold<int>(
                          0,
                          (sum, c) => sum + c.studentUnreadCount,
                        ),
                      ),
                      SizedBox(height: AppSizes.h8),
                      Expanded(child: _buildList(context, state, cubit)),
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

  Widget _buildList(
    BuildContext context,
    ChatInboxState state,
    ChatInboxCubit cubit,
  ) {
    if (state.status == ChatInboxStatus.loading) {
      return const ChatMessagesShimmer();
    }
    if (state.status == ChatInboxStatus.error && state.failure != null) {
      return AppPullRefresh.fill(
        onRefresh: cubit.refresh,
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
                  onPressed: cubit.load,
                  child: Text(context.tr('chat_retry')),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final items = state.visibleConversations;
    if (items.isEmpty) {
      return AppPullRefresh.fill(
        onRefresh: cubit.refresh,
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(AppSizes.p24),
            child: Text(
              _emptyLabel(state.tab),
              textAlign: TextAlign.center,
              style: StylesManager.subtitleRegular(
                context.appColors.subtitle,
              ),
            ),
          ),
        ),
      );
    }

    return AppPullRefresh(
      onRefresh: cubit.refresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsetsDirectional.only(
          start: AppSizes.p16,
          end: AppSizes.p16,
          top: AppSizes.h8,
          bottom: AppSizes.h24,
        ),
        itemCount: items.length,
        separatorBuilder: (_, index) => SizedBox(height: AppSizes.h8),
        itemBuilder: (context, index) {
          final conversation = items[index];
          return ChatConversationTile(
            conversation: conversation,
            onTap: () async {
              await ChatNavigator.openThread(
                context,
                target: conversation.asTarget.copyWith(
                  title: _threadTitle(context, conversation),
                  subtitle: conversation.displaySubtitle,
                ),
              );
              if (context.mounted) cubit.refresh();
            },
          );
        },
      ),
    );
  }

  String _emptyLabel(ChatInboxTab tab) {
    return switch (tab) {
      ChatInboxTab.support => 'chat_inbox_empty_support'.tr(),
      ChatInboxTab.services => 'chat_inbox_empty_services'.tr(),
      ChatInboxTab.instructors => 'chat_inbox_empty_instructors'.tr(),
    };
  }

  String _threadTitle(BuildContext context, ChatConversation conversation) {
    switch (conversation.type) {
      case ChatConversationType.support:
        return context.tr('chat_title');
      case ChatConversationType.instructor:
        final name = conversation.displayTitle;
        return name.isEmpty ? context.tr('chat_instructor_fallback') : name;
      case ChatConversationType.service:
        final name = conversation.displayTitle;
        return name.isEmpty ? context.tr('chat_service_fallback') : name;
    }
  }
}

class _InboxTabs extends StatelessWidget {
  const _InboxTabs({
    required this.selected,
    required this.onSelected,
    required this.supportUnread,
    required this.serviceUnread,
    required this.instructorUnread,
  });

  final ChatInboxTab selected;
  final ValueChanged<ChatInboxTab> onSelected;
  final int supportUnread;
  final int serviceUnread;
  final int instructorUnread;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.h(40),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsetsDirectional.symmetric(horizontal: AppSizes.p16),
        children: [
          _tabChip(
            context,
            ChatInboxTab.support,
            'chat_inbox_tab_support'.tr(),
            supportUnread,
          ),
          SizedBox(width: AppSizes.p8),
          _tabChip(
            context,
            ChatInboxTab.services,
            'chat_inbox_tab_services'.tr(),
            serviceUnread,
          ),
          SizedBox(width: AppSizes.p8),
          _tabChip(
            context,
            ChatInboxTab.instructors,
            'chat_inbox_tab_instructors'.tr(),
            instructorUnread,
          ),
        ],
      ),
    );
  }

  Widget _tabChip(
    BuildContext context,
    ChatInboxTab tab,
    String label,
    int unread,
  ) {
    final isSelected = selected == tab;
    final colors = context.appColors;
    final text = unread > 0 ? '$label ($unread)' : label;
    return Material(
      color: isSelected
          ? ColorsManager.otpActiveBorder
          : (context.isDarkMode ? colors.surface : ColorsManager.white),
      borderRadius: BorderRadius.circular(AppSizes.rFull),
      child: InkWell(
        onTap: () => onSelected(tab),
        borderRadius: BorderRadius.circular(AppSizes.rFull),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppSizes.p16,
            vertical: AppSizes.p8,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSizes.rFull),
            border: isSelected ? null : Border.all(color: colors.tileBorder),
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: StylesManager.subtitleRegular(
              isSelected ? ColorsManager.white : colors.subtitle,
            ).copyWith(
              fontSize: AppSizes.sp13,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _InboxBackButton extends StatelessWidget {
  const _InboxBackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    return Material(
      color: isDark
          ? colors.surface
          : colors.buttonBackground.withValues(alpha: 0.9),
      shape: const CircleBorder(),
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
