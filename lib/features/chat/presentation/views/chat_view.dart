import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failure_message.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';
import 'package:elite_academy/core/widgets/app_pull_refresh.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/shimmer/shimmer_skeletons.dart';
import 'package:elite_academy/core/widgets/user_avatar.dart';
import 'package:elite_academy/features/course_details/presentation/views/course_details_view.dart';
import 'package:elite_academy/features/chat/domain/chat_access.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_thread_target.dart';
import 'package:elite_academy/features/chat/domain/repositories/chat_repository.dart';
import 'package:elite_academy/features/chat/domain/usecases/ensure_chat_conversation_usecase.dart';
import 'package:elite_academy/features/chat/domain/usecases/ensure_instructor_chat_usecase.dart';
import 'package:elite_academy/features/chat/domain/usecases/ensure_service_chat_usecase.dart';
import 'package:elite_academy/features/chat/domain/usecases/get_chat_messages_usecase.dart';
import 'package:elite_academy/features/chat/domain/usecases/mark_chat_read_usecase.dart';
import 'package:elite_academy/features/chat/domain/usecases/send_chat_message_usecase.dart';
import 'package:elite_academy/features/chat/domain/usecases/upload_chat_attachment_usecase.dart';
import 'package:elite_academy/features/chat/presentation/cubits/chat_cubit.dart';
import 'package:elite_academy/features/chat/presentation/widgets/chat_empty_state.dart';
import 'package:elite_academy/features/chat/presentation/widgets/chat_input_bar.dart';
import 'package:elite_academy/features/chat/presentation/widgets/chat_instructor_gated_state.dart';
import 'package:elite_academy/features/chat/presentation/widgets/chat_message_bubble.dart';
import 'package:elite_academy/features/chat/services/chat_audio_player_service.dart';
import 'package:elite_academy/features/chat/services/chat_voice_recorder_service.dart';

class ChatView extends StatelessWidget {
  const ChatView({
    super.key,
    this.target = const ChatThreadTarget.support(),
  });

  static const String routeName = '/chat/thread';

  final ChatThreadTarget target;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ChatCubit(
        target: target,
        ensureChatConversationUseCase:
            context.read<EnsureChatConversationUseCase>(),
        ensureInstructorChatUseCase:
            context.read<EnsureInstructorChatUseCase>(),
        ensureServiceChatUseCase: context.read<EnsureServiceChatUseCase>(),
        getChatMessagesUseCase: context.read<GetChatMessagesUseCase>(),
        sendChatMessageUseCase: context.read<SendChatMessageUseCase>(),
        uploadChatAttachmentUseCase:
            context.read<UploadChatAttachmentUseCase>(),
        markChatReadUseCase: context.read<MarkChatReadUseCase>(),
        chatRepository: context.read<ChatRepository>(),
        audioPlayerService: context.read<ChatAudioPlayerService>(),
        voiceRecorderService: context.read<ChatVoiceRecorderService>(),
      )..load(),
      child: const _ChatBody(),
    );
  }
}

class _ChatBody extends StatefulWidget {
  const _ChatBody();

  @override
  State<_ChatBody> createState() => _ChatBodyState();
}

class _ChatBodyState extends State<_ChatBody> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final cubit = context.read<ChatCubit>();
    if (state == AppLifecycleState.resumed) {
      cubit.onAppResumed();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      cubit.onAppPaused();
    }
  }

  @override
  Widget build(BuildContext context) {
    AppSizes.init(context);
    final colors = context.appColors;
    final cubit = context.read<ChatCubit>();

    return BlocBuilder<ChatCubit, ChatState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: colors.scaffoldBackground,
          resizeToAvoidBottomInset: true,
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
                          _ChatBackButton(
                            onPressed: () => Navigator.of(context).maybePop(),
                          ),
                          SizedBox(width: AppSizes.p12),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _headerTitle(context, state),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: StylesManager.titleBold(
                                    ColorsManager.white,
                                  ).copyWith(fontSize: AppSizes.sp16),
                                ),
                                if (_headerSubtitle(context, state).isNotEmpty &&
                                    !state.isPeerTyping &&
                                    state.isSocketConnected)
                                  Text(
                                    _headerSubtitle(context, state),
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: StylesManager.subtitleRegular(
                                      ColorsManager.white.withValues(alpha: 0.8),
                                    ).copyWith(fontSize: AppSizes.sp11),
                                  )
                                else if (state.isPeerTyping)
                                  Text(
                                    'chat_typing'.tr(),
                                    style: StylesManager.subtitleRegular(
                                      ColorsManager.white.withValues(alpha: 0.8),
                                    ).copyWith(fontSize: AppSizes.sp11),
                                  )
                                else if (!state.isSocketConnected &&
                                    state.status == ChatStatus.loaded)
                                  Text(
                                    'chat_reconnecting'.tr(),
                                    style: StylesManager.subtitleRegular(
                                      ColorsManager.white.withValues(alpha: 0.7),
                                    ).copyWith(fontSize: AppSizes.sp11),
                                  ),
                              ],
                            ),
                          ),
                          SizedBox(width: AppSizes.p12),
                          _headerAvatar(state),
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
                      Expanded(child: _buildMessages(context, state, cubit)),
                      if (!state.hasError) ChatInputBar(cubit: cubit),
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

  String _headerTitle(BuildContext context, ChatState state) {
    final conversation = state.conversation;
    final target = state.target;
    switch (target.type) {
      case ChatConversationType.support:
        return context.tr('chat_title');
      case ChatConversationType.instructor:
        final name = (conversation?.instructorName ?? target.title ?? '')
            .trim();
        return name.isEmpty ? context.tr('chat_instructor_fallback') : name;
      case ChatConversationType.service:
        final name = (conversation?.serviceTitle ?? target.title ?? '').trim();
        return name.isEmpty ? context.tr('chat_service_fallback') : name;
    }
  }

  String _headerSubtitle(BuildContext context, ChatState state) {
    final conversation = state.conversation;
    final target = state.target;
    switch (target.type) {
      case ChatConversationType.support:
        return '';
      case ChatConversationType.instructor:
        return (conversation?.courseTitle ?? target.subtitle ?? '').trim();
      case ChatConversationType.service:
        return context.tr('chat_service_header_subtitle');
    }
  }

  Widget _headerAvatar(ChatState state) {
    final target = state.target;
    if (target.type == ChatConversationType.instructor) {
      final name = (state.conversation?.instructorName ?? target.title ?? '')
          .trim();
      return UserAvatar(
        name: name.isEmpty ? '?' : name,
        imageUrl: state.conversation?.instructorAvatarUrl ?? target.avatarUrl,
        size: AppSizes.w(36),
        backgroundColor: ColorsManager.white.withValues(alpha: 0.18),
        foregroundColor: ColorsManager.white,
      );
    }
    return CircleAvatar(
      radius: AppSizes.w(18),
      backgroundColor: ColorsManager.white.withValues(alpha: 0.12),
      backgroundImage: const AssetImage(AssetsManager.appLogo),
    );
  }

  Widget _buildMessages(
    BuildContext context,
    ChatState state,
    ChatCubit cubit,
  ) {
    if (state.isLoading) {
      return const ChatMessagesShimmer();
    }
    if (state.hasError) {
      if (isInstructorEnrollmentChatFailure(state.failure)) {
        return ChatInstructorGatedState(
          onEnroll: () {
            final courseId = cubit.target.courseId?.trim() ?? '';
            if (courseId.isEmpty) {
              Navigator.of(context).maybePop();
              return;
            }
            Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => CourseDetailsView(courseId: courseId),
              ),
            );
          },
          onBack: () => Navigator.of(context).maybePop(),
        );
      }
      return Center(
        child: Padding(
          padding: EdgeInsets.all(AppSizes.p24),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: AppSizes.w(360)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.forum_outlined,
                  size: AppSizes.sp36,
                  color: context.appColors.subtitle,
                ),
                SizedBox(height: AppSizes.h16),
                Text(
                  failureMessage(state.failure!),
                  textAlign: TextAlign.center,
                  style: StylesManager.subtitleRegular(
                    context.appColors.onSurface,
                  ).copyWith(
                    fontSize: AppSizes.sp14,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: AppSizes.h20),
                PrimaryButton(
                  label: context.tr('chat_retry'),
                  onPressed: cubit.load,
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (state.isEmpty) {
      return AppPullRefresh.fill(
        onRefresh: cubit.refresh,
        child: const ChatEmptyState(),
      );
    }

    return AppPullRefresh(
      onRefresh: cubit.refresh,
      child: ListView.builder(
      controller: cubit.scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsetsDirectional.only(
        start: AppSizes.p16,
        end: AppSizes.p16,
        top: AppSizes.h20,
        bottom: AppSizes.h8,
      ),
      itemCount: state.messages.length + (state.isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (state.isLoadingMore && index == 0) {
          return const Padding(
            padding: EdgeInsets.all(8),
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }
        final messageIndex = state.isLoadingMore ? index - 1 : index;
        return ChatMessageBubble(
          message: state.messages[messageIndex],
          cubit: cubit,
        );
      },
    ),
    );
  }
}

class _ChatBackButton extends StatelessWidget {
  const _ChatBackButton({required this.onPressed});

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
