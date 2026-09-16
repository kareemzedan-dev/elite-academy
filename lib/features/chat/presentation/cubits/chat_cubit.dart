import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/core/utils/pull_to_refresh.dart';
import 'package:elite_academy/core/widgets/app_remote_image.dart';
import 'package:elite_academy/features/chat/domain/chat_message_merger.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_attachment.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_conversation.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_message.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_thread_target.dart';
import 'package:elite_academy/features/chat/domain/repositories/chat_repository.dart';
import 'package:elite_academy/features/chat/domain/usecases/ensure_chat_conversation_usecase.dart';
import 'package:elite_academy/features/chat/domain/usecases/ensure_instructor_chat_usecase.dart';
import 'package:elite_academy/features/chat/domain/usecases/ensure_service_chat_usecase.dart';
import 'package:elite_academy/features/chat/domain/usecases/get_chat_messages_usecase.dart';
import 'package:elite_academy/features/chat/domain/usecases/mark_chat_read_usecase.dart';
import 'package:elite_academy/features/chat/domain/usecases/send_chat_message_usecase.dart';
import 'package:elite_academy/features/chat/domain/usecases/upload_chat_attachment_usecase.dart';
import 'package:elite_academy/features/chat/services/chat_audio_player_service.dart';
import 'package:elite_academy/features/chat/services/chat_voice_recorder_service.dart';

enum ChatStatus { initial, loading, loaded, error }

class ChatState extends Equatable {
  const ChatState({
    this.status = ChatStatus.initial,
    this.conversation,
    this.messages = const [],
    this.failure,
    this.isPeerTyping = false,
    this.isSocketConnected = false,
    this.hasMore = false,
    this.nextCursor,
    this.isLoadingMore = false,
    this.isRecording = false,
    this.recordingElapsed = Duration.zero,
    this.playingMessageId,
    this.playbackPosition = Duration.zero,
    this.playbackDuration = Duration.zero,
    this.uploadingClientIds = const {},
    this.target = const ChatThreadTarget.support(),
  });

  final ChatStatus status;
  final ChatConversation? conversation;
  final List<ChatMessage> messages;
  final Failure? failure;
  final bool isPeerTyping;
  final bool isSocketConnected;
  final bool hasMore;
  final String? nextCursor;
  final bool isLoadingMore;
  final bool isRecording;
  final Duration recordingElapsed;
  final String? playingMessageId;
  final Duration playbackPosition;
  final Duration playbackDuration;
  final Set<String> uploadingClientIds;
  final ChatThreadTarget target;

  bool get isEmpty => status == ChatStatus.loaded && messages.isEmpty;
  bool get isLoading => status == ChatStatus.loading;
  bool get hasError => status == ChatStatus.error;

  ChatState copyWith({
    ChatStatus? status,
    ChatConversation? conversation,
    List<ChatMessage>? messages,
    Failure? failure,
    bool clearFailure = false,
    bool? isPeerTyping,
    bool? isSocketConnected,
    bool? hasMore,
    String? nextCursor,
    bool clearNextCursor = false,
    bool? isLoadingMore,
    bool? isRecording,
    Duration? recordingElapsed,
    String? playingMessageId,
    bool clearPlaying = false,
    Duration? playbackPosition,
    Duration? playbackDuration,
    Set<String>? uploadingClientIds,
    ChatThreadTarget? target,
  }) {
    return ChatState(
      status: status ?? this.status,
      conversation: conversation ?? this.conversation,
      messages: messages ?? this.messages,
      failure: clearFailure ? null : (failure ?? this.failure),
      isPeerTyping: isPeerTyping ?? this.isPeerTyping,
      isSocketConnected: isSocketConnected ?? this.isSocketConnected,
      hasMore: hasMore ?? this.hasMore,
      nextCursor: clearNextCursor ? null : (nextCursor ?? this.nextCursor),
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isRecording: isRecording ?? this.isRecording,
      recordingElapsed: recordingElapsed ?? this.recordingElapsed,
      playingMessageId:
          clearPlaying ? null : (playingMessageId ?? this.playingMessageId),
      playbackPosition: playbackPosition ?? this.playbackPosition,
      playbackDuration: playbackDuration ?? this.playbackDuration,
      uploadingClientIds: uploadingClientIds ?? this.uploadingClientIds,
      target: target ?? this.target,
    );
  }

  @override
  List<Object?> get props => [
        status,
        conversation,
        messages,
        failure,
        isPeerTyping,
        isSocketConnected,
        hasMore,
        nextCursor,
        isLoadingMore,
        isRecording,
        recordingElapsed,
        playingMessageId,
        playbackPosition,
        playbackDuration,
        uploadingClientIds,
        target,
      ];
}

class ChatCubit extends Cubit<ChatState> {
  ChatCubit({
    required this.target,
    required EnsureChatConversationUseCase ensureChatConversationUseCase,
    required EnsureInstructorChatUseCase ensureInstructorChatUseCase,
    required EnsureServiceChatUseCase ensureServiceChatUseCase,
    required GetChatMessagesUseCase getChatMessagesUseCase,
    required SendChatMessageUseCase sendChatMessageUseCase,
    required UploadChatAttachmentUseCase uploadChatAttachmentUseCase,
    required MarkChatReadUseCase markChatReadUseCase,
    required ChatRepository chatRepository,
    required ChatAudioPlayerService audioPlayerService,
    required ChatVoiceRecorderService voiceRecorderService,
  })  : _ensureChatConversationUseCase = ensureChatConversationUseCase,
        _ensureInstructorChatUseCase = ensureInstructorChatUseCase,
        _ensureServiceChatUseCase = ensureServiceChatUseCase,
        _getChatMessagesUseCase = getChatMessagesUseCase,
        _sendChatMessageUseCase = sendChatMessageUseCase,
        _uploadChatAttachmentUseCase = uploadChatAttachmentUseCase,
        _markChatReadUseCase = markChatReadUseCase,
        _repository = chatRepository,
        _audioPlayer = audioPlayerService,
        _voiceRecorder = voiceRecorderService,
        super(ChatState(target: target));

  final ChatThreadTarget target;
  final EnsureChatConversationUseCase _ensureChatConversationUseCase;
  final EnsureInstructorChatUseCase _ensureInstructorChatUseCase;
  final EnsureServiceChatUseCase _ensureServiceChatUseCase;
  final GetChatMessagesUseCase _getChatMessagesUseCase;
  final SendChatMessageUseCase _sendChatMessageUseCase;
  final UploadChatAttachmentUseCase _uploadChatAttachmentUseCase;
  final MarkChatReadUseCase _markChatReadUseCase;
  final ChatRepository _repository;
  final ChatAudioPlayerService _audioPlayer;
  final ChatVoiceRecorderService _voiceRecorder;

  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  final Uuid _uuid = const Uuid();

  final List<StreamSubscription<dynamic>> _subs = [];
  Timer? _typingDebounce;
  Timer? _typingStopTimer;
  bool _isTypingEmitted = false;
  bool _listenersBound = false;
  final Set<String> _inFlightUploads = {};
  bool _refreshing = false;

  Future<void> load() async {
    emit(state.copyWith(status: ChatStatus.loading, clearFailure: true));

    final conversationResult = await _resolveConversation();
    if (conversationResult.isFailure) {
      emit(state.copyWith(
        status: ChatStatus.error,
        failure: conversationResult.failureOrNull,
      ));
      return;
    }

    final conversation = conversationResult.dataOrNull!;
    emit(state.copyWith(conversation: conversation));

    await _repository.connectRealtime();
    await _repository.joinConversation(conversation.id);
    _bindRealtimeListeners();

    final messagesResult = await _getChatMessagesUseCase(
      type: conversation.type,
      conversationId: conversation.id,
      limit: 50,
    );
    messagesResult.fold(
      onFailure: (failure) => emit(state.copyWith(
        status: ChatStatus.error,
        failure: failure,
      )),
      onSuccess: (page) {
        emit(state.copyWith(
          status: ChatStatus.loaded,
          messages: page.items,
          hasMore: page.hasMore,
          nextCursor: page.nextCursor,
          isSocketConnected: _repository.isRealtimeConnected,
        ));
        _scrollToBottom(force: true);
        _markConversationRead();
      },
    );
  }

  Future<Result<ChatConversation>> _resolveConversation() async {
    final existingId = target.conversationId?.trim();
    if (existingId != null && existingId.isNotEmpty) {
      return Success(
        ChatConversation(
          id: existingId,
          type: target.type,
          instructorId: target.instructorId,
          courseId: target.courseId,
          orderId: target.orderId,
          instructorName: target.title,
          courseTitle: target.type == ChatConversationType.instructor
              ? target.subtitle
              : null,
          serviceTitle: target.type == ChatConversationType.service
              ? target.title
              : null,
          instructorAvatarUrl: target.avatarUrl,
        ),
      );
    }

    switch (target.type) {
      case ChatConversationType.support:
        return _ensureChatConversationUseCase();
      case ChatConversationType.instructor:
        final instructorId = target.instructorId?.trim() ?? '';
        final courseId = target.courseId?.trim() ?? '';
        if (instructorId.isEmpty || courseId.isEmpty) {
          return const Err(
            UnknownFailure(
              message: 'Instructor chat requires instructorId and courseId',
            ),
          );
        }
        return _ensureInstructorChatUseCase(
          instructorId: instructorId,
          courseId: courseId,
        );
      case ChatConversationType.service:
        final orderId = target.orderId?.trim() ?? '';
        if (orderId.isEmpty) {
          return const Err(
            UnknownFailure(message: 'Service chat requires orderId'),
          );
        }
        return _ensureServiceChatUseCase(orderId: orderId);
    }
  }

  Future<Result<ChatMessagesPage>> _loadMessagesPage() {
    final conversation = state.conversation;
    return _getChatMessagesUseCase(
      type: conversation?.type ?? target.type,
      conversationId: conversation?.id,
      limit: 50,
    );
  }

  Future<void> refresh() {
    return runPullToRefresh(
      screen: 'Chat',
      isBusy: () => _refreshing,
      setBusy: (busy) => _refreshing = busy,
      action: () async {
        if (state.conversation == null) {
          final conversationResult = await _resolveConversation();
          if (conversationResult.isFailure) {
            debugPrint(
              '[PullToRefresh][Chat] failed: ${conversationResult.failureOrNull}',
            );
            return false;
          }
          final conversation = conversationResult.dataOrNull!;
          if (!isClosed) emit(state.copyWith(conversation: conversation));
          await _repository.connectRealtime();
          await _repository.joinConversation(conversation.id);
          _bindRealtimeListeners();
        }

        final result = await _loadMessagesPage();
        return result.fold(
          onFailure: (failure) {
            debugPrint('[PullToRefresh][Chat] failed: $failure');
            return false;
          },
          onSuccess: (page) {
            if (isClosed) return false;
            final merged = ChatMessageMerger.mergeRecovered(
              state.messages,
              page.items,
            );
            emit(state.copyWith(
              status: ChatStatus.loaded,
              messages: merged,
              hasMore: page.hasMore || state.hasMore,
              nextCursor: state.nextCursor ?? page.nextCursor,
              isSocketConnected: _repository.isRealtimeConnected,
              clearFailure: true,
            ));
            _markConversationRead();
            return true;
          },
        );
      },
    );
  }

  void _bindRealtimeListeners() {
    if (_listenersBound) return;
    _listenersBound = true;

    messageController.addListener(_onInputChanged);
    scrollController.addListener(_onScroll);

    _subs.add(_repository.connectionChanges.listen((connected) {
      debugPrint('[ChatSocket] connectionChanges connected=$connected');
      if (!isClosed) {
        emit(state.copyWith(isSocketConnected: connected));
      }
    }));

    _subs.add(_repository.reconnectHooks.listen((_) async {
      debugPrint('[ChatRealtime] reconnect hook — recover missed messages');
      // Socket layer already force-rejoins the conversation on reconnect.
      await _recoverMissedMessages();
    }));

    _subs.add(_repository.messageNew.listen(_onMessageNew));
    _subs.add(_repository.messageFailed.listen(_onMessageFailed));
    _subs.add(_repository.messageDelivered.listen(_onMessageDelivered));
    _subs.add(_repository.messageSeen.listen(_onMessageSeen));
    _subs.add(_repository.typingEvents.listen(_onTypingEvent));
    _subs.add(_repository.conversationUpdated.listen((incoming) {
      final current = state.conversation;
      if (current == null || incoming.id != current.id) return;
      if (!isClosed) {
        emit(state.copyWith(conversation: current.mergedWithUpdate(incoming)));
      }
    }));

    _subs.add(_voiceRecorder.elapsedChanges.listen((elapsed) {
      if (!isClosed && state.isRecording) {
        emit(state.copyWith(recordingElapsed: elapsed));
      }
    }));

    _subs.add(_audioPlayer.positionChanges.listen((tuple) {
      if (isClosed) return;
      final (id, position, duration) = tuple;
      emit(state.copyWith(
        playingMessageId: id,
        playbackPosition: position,
        playbackDuration: duration,
        clearPlaying: id == null,
      ));
    }));
  }

  Future<void> _recoverMissedMessages() async {
    final result = await _loadMessagesPage();
    result.fold(
      onFailure: (f) => debugPrint('[ChatRealtime] recover failed $f'),
      onSuccess: (page) {
        if (isClosed) return;
        final merged = ChatMessageMerger.mergeRecovered(
          state.messages,
          page.items,
        );
        emit(state.copyWith(
          messages: merged,
          hasMore: page.hasMore || state.hasMore,
          nextCursor: state.nextCursor ?? page.nextCursor,
        ));
        _markConversationRead();
      },
    );
  }

  void _onScroll() {
    if (_refreshing) return;
    if (!scrollController.hasClients) return;
    if (scrollController.position.pixels <= 80) {
      loadOlder();
    }
  }

  Future<void> loadOlder() async {
    if (_refreshing || state.isLoadingMore || !state.hasMore) return;
    final cursor = state.nextCursor;
    if (cursor == null || cursor.isEmpty) return;

    emit(state.copyWith(isLoadingMore: true));
    final result = await _getChatMessagesUseCase(
      type: state.conversation?.type ?? target.type,
      conversationId: state.conversation?.id,
      cursor: cursor,
      limit: 50,
    );
    result.fold(
      onFailure: (_) {
        if (!isClosed) emit(state.copyWith(isLoadingMore: false));
      },
      onSuccess: (page) {
        if (isClosed) return;
        emit(state.copyWith(
          isLoadingMore: false,
          messages: ChatMessageMerger.mergeOlderPage(
            state.messages,
            page.items,
          ),
          hasMore: page.hasMore,
          nextCursor: page.nextCursor,
          clearNextCursor: page.nextCursor == null,
        ));
      },
    );
  }

  void _onInputChanged() {
    final text = messageController.text.trim();
    final conversationId = state.conversation?.id;
    if (conversationId == null) return;

    if (text.isEmpty) {
      _stopTyping(conversationId);
      return;
    }

    if (!_isTypingEmitted) {
      _repository.emitTypingStart(conversationId);
      _isTypingEmitted = true;
      debugPrint('[ChatTyping] local start');
    }

    _typingDebounce?.cancel();
    _typingDebounce = Timer(const Duration(milliseconds: 1200), () {
      _stopTyping(conversationId);
    });
  }

  void _stopTyping(String conversationId) {
    _typingDebounce?.cancel();
    if (!_isTypingEmitted) return;
    _repository.emitTypingStop(conversationId);
    _isTypingEmitted = false;
    debugPrint('[ChatTyping] local stop');
  }

  void _onTypingEvent(ChatTypingEvent event) {
    final conversationId = state.conversation?.id;
    if (conversationId == null || event.conversationId != conversationId) {
      return;
    }
    // Only show typing for the other party (support).
    final sender = event.senderType?.toLowerCase();
    if (sender == 'user') return;

    _typingStopTimer?.cancel();
    if (!isClosed) emit(state.copyWith(isPeerTyping: event.isTyping));
    if (event.isTyping) {
      _typingStopTimer = Timer(const Duration(seconds: 4), () {
        if (!isClosed) emit(state.copyWith(isPeerTyping: false));
      });
    }
  }

  void _onMessageNew(ChatMessage message) {
    debugPrint(
      '[ChatMessage] message:new id=${message.id} '
      'clientMessageId=${message.clientMessageId}',
    );
    if (isClosed) return;
    final conversationId = state.conversation?.id;
    if (conversationId != null &&
        message.conversationId != null &&
        message.conversationId != conversationId) {
      return;
    }

    final existingIndex =
        ChatMessageMerger.indexOf(state.messages, message);
    final mergedExisting = existingIndex >= 0;
    debugPrint(
      '[ChatMessage] merged existing optimistic message=$mergedExisting',
    );

    final next = ChatMessageMerger.upsert(state.messages, message);
    emit(state.copyWith(messages: next, status: ChatStatus.loaded));
    if (!message.isFromUser) {
      final upTo = message.id.trim();
      if (upTo.isNotEmpty && !upTo.startsWith('local_')) {
        _markConversationRead(upToMessageId: upTo);
      }
      _scrollToBottom();
    } else {
      _scrollToBottom();
    }
  }

  void _onMessageFailed(ChatMessageFailedEvent event) {
    debugPrint(
      '[ChatMessage] message:failed clientMessageId=${event.clientMessageId} '
      'error=${event.error}',
    );
    if (isClosed) return;

    ChatMessage? failed;
    for (final m in state.messages) {
      if (m.clientMessageId == event.clientMessageId) {
        failed = m;
        break;
      }
    }

    // Idempotent REST fallback for socket validation failures.
    final err = (event.error ?? '').toUpperCase();
    if (failed != null &&
        failed.hasText &&
        err.contains('INVALID_PAYLOAD')) {
      debugPrint(
        '[ChatMessage] INVALID_PAYLOAD — REST fallback '
        'clientMessageId=${event.clientMessageId}',
      );
      _restFallbackText(
        text: failed.text!.trim(),
        clientMessageId: event.clientMessageId,
      );
      return;
    }

    final next = state.messages.map((m) {
      if (m.clientMessageId == event.clientMessageId) {
        return m.copyWith(
          deliveryStatus: ChatDeliveryStatus.failed,
          failureMessage: event.error ?? 'Failed',
        );
      }
      return m;
    }).toList();
    emit(state.copyWith(messages: next));
  }

  void _onMessageDelivered(ChatDeliveryEvent event) {
    debugPrint(
      '[ChatRealtime] delivered messageId=${event.messageId} '
      'client=${event.clientMessageId}',
    );
    if (isClosed) return;
    final next = state.messages.map((m) {
      final matchId =
          event.messageId != null && event.messageId!.isNotEmpty && m.id == event.messageId;
      final matchClient = event.clientMessageId != null &&
          event.clientMessageId!.isNotEmpty &&
          m.clientMessageId == event.clientMessageId;
      if (!matchId && !matchClient) return m;
      if (m.deliveryStatus == ChatDeliveryStatus.seen) return m;
      return m.copyWith(
        deliveryStatus: ChatDeliveryStatus.delivered,
        deliveredAt: event.deliveredAt ?? DateTime.now(),
      );
    }).toList();
    emit(state.copyWith(messages: next));
  }

  void _onMessageSeen(ChatSeenEvent event) {
    debugPrint(
      '[ChatRead] seen upTo=${event.upToMessageId} ids=${event.messageIds}',
    );
    if (isClosed) return;
    final next = state.messages.map((m) {
      final byList = event.messageIds.contains(m.id);
      final byUpTo = event.upToMessageId != null &&
          event.upToMessageId!.isNotEmpty &&
          m.isFromUser &&
          _isAtOrBefore(m.id, event.upToMessageId!, state.messages);
      // If only conversation-level seen without specifics, mark all outbound.
      final byConversation = event.upToMessageId == null &&
          event.messageIds.isEmpty &&
          m.isFromUser &&
          m.deliveryStatus != ChatDeliveryStatus.failed &&
          m.deliveryStatus != ChatDeliveryStatus.sending;
      if (byList || byUpTo || byConversation) {
        return m.copyWith(
          deliveryStatus: ChatDeliveryStatus.seen,
          isRead: true,
          readAt: event.readAt ?? DateTime.now(),
        );
      }
      return m;
    }).toList();
    emit(state.copyWith(messages: next));
  }

  bool _isAtOrBefore(
    String messageId,
    String upToMessageId,
    List<ChatMessage> messages,
  ) {
    if (messageId == upToMessageId) return true;
    var seenUpTo = false;
    for (final m in messages.reversed) {
      if (m.id == upToMessageId) seenUpTo = true;
      if (m.id == messageId) return seenUpTo || m.id == upToMessageId;
    }
    return false;
  }

  Future<void> _markConversationRead({String? upToMessageId}) async {
    final conversationId = state.conversation?.id;
    if (conversationId == null) return;

    String? upTo = upToMessageId?.trim();
    if (upTo != null && (upTo.isEmpty || upTo.startsWith('local_'))) {
      upTo = null;
    }

    if (upTo == null || upTo.isEmpty) {
      for (var i = state.messages.length - 1; i >= 0; i--) {
        final m = state.messages[i];
        if (!m.isFromUser &&
            m.id.isNotEmpty &&
            !m.id.startsWith('local_')) {
          upTo = m.id;
          break;
        }
      }
    }

    if (upTo == null || upTo.isEmpty) {
      debugPrint(
        '[ChatRead] no incoming message id yet — REST mark-all without upTo',
      );
      await _markChatReadUseCase(
        type: state.conversation?.type ?? target.type,
        conversationId: conversationId,
      );
      return;
    }

    debugPrint('[ChatRead] mark read upTo=$upTo');
    _repository.emitMessageSeen(
      conversationId: conversationId,
      upToMessageId: upTo,
    );
    await _markChatReadUseCase(
      type: state.conversation?.type ?? target.type,
      conversationId: conversationId,
      upToMessageId: upTo,
    );
  }

  Future<void> sendMessage() async {
    final text = messageController.text.trim();
    if (text.isEmpty) {
      debugPrint('[ChatMessage] skip send — empty text');
      return;
    }
    final conversation = state.conversation;
    if (conversation == null || conversation.id.trim().isEmpty) {
      debugPrint('[ChatMessage] skip send — missing conversationId');
      return;
    }

    final clientMessageId = _uuid.v4();
    messageController.clear();
    _stopTyping(conversation.id);

    final optimistic = ChatMessage(
      id: 'local_$clientMessageId',
      conversationId: conversation.id,
      sender: ChatMessageSender.user,
      text: text,
      clientMessageId: clientMessageId,
      sentAt: DateTime.now(),
      createdAt: DateTime.now(),
      deliveryStatus: ChatDeliveryStatus.sending,
    );

    emit(state.copyWith(
      messages: [...state.messages, optimistic],
      status: ChatStatus.loaded,
      clearFailure: true,
    ));
    _scrollToBottom();

    await _dispatchText(
      text: text,
      clientMessageId: clientMessageId,
      conversationId: conversation.id,
    );
  }

  Future<void> _dispatchText({
    required String text,
    required String clientMessageId,
    required String conversationId,
  }) async {
    try {
      if (_repository.isRealtimeConnected) {
        _repository.sendTextRealtime(
          conversationId: conversationId,
          message: text,
          clientMessageId: clientMessageId,
        );
        // Soft confirm as sent; message:new / failed / REST fallback finalize.
        _markLocalStatus(clientMessageId, ChatDeliveryStatus.sent);
        return;
      }
    } catch (e) {
      debugPrint('[ChatMessage] socket send failed, REST fallback: $e');
    }

    await _restFallbackText(
      text: text,
      clientMessageId: clientMessageId,
    );
  }

  Future<void> _restFallbackText({
    required String text,
    required String clientMessageId,
  }) async {
    final result = await _sendChatMessageUseCase(
      type: state.conversation?.type ?? target.type,
      conversationId: state.conversation?.id,
      message: text,
      clientMessageId: clientMessageId,
    );
    result.fold(
      onFailure: (failure) {
        _markLocalFailed(clientMessageId, failure.message);
      },
      onSuccess: (message) {
        if (isClosed) return;
        debugPrint(
          '[ChatMessage] REST confirm id=${message.id} '
          'clientMessageId=${message.clientMessageId}',
        );
        emit(state.copyWith(
          messages: ChatMessageMerger.upsert(state.messages, message),
        ));
      },
    );
  }

  void _markLocalStatus(String clientMessageId, ChatDeliveryStatus status) {
    if (isClosed) return;
    final next = state.messages.map((m) {
      if (m.clientMessageId == clientMessageId &&
          m.deliveryStatus != ChatDeliveryStatus.failed) {
        return m.copyWith(deliveryStatus: status);
      }
      return m;
    }).toList();
    emit(state.copyWith(messages: next));
  }

  void _markLocalFailed(String clientMessageId, String error) {
    if (isClosed) return;
    final next = state.messages.map((m) {
      if (m.clientMessageId == clientMessageId) {
        return m.copyWith(
          deliveryStatus: ChatDeliveryStatus.failed,
          failureMessage: error,
        );
      }
      return m;
    }).toList();
    emit(state.copyWith(messages: next));
  }

  Future<void> retryMessage(ChatMessage message) async {
    final clientMessageId = message.clientMessageId;
    if (clientMessageId == null || clientMessageId.isEmpty) return;
    if (message.deliveryStatus != ChatDeliveryStatus.failed) return;

    if (message.hasAttachment || message.localFilePath != null) {
      await _retryUpload(message);
      return;
    }

    final text = message.text?.trim() ?? '';
    if (text.isEmpty || state.conversation == null) return;

    final reset = message.copyWith(
      deliveryStatus: ChatDeliveryStatus.sending,
      clearFailure: true,
    );
    emit(state.copyWith(
      messages: ChatMessageMerger.upsert(state.messages, reset),
    ));

    await _dispatchText(
      text: text,
      clientMessageId: clientMessageId,
      conversationId: state.conversation!.id,
    );
  }

  Future<void> sendAttachment({
    required ChatUploadKind kind,
    required String filePath,
    String? fileName,
    String? mimeType,
    double? durationSeconds,
    String? existingClientMessageId,
  }) async {
    final conversation = state.conversation;
    if (conversation == null) return;

    final clientMessageId = existingClientMessageId ?? _uuid.v4();
    if (_inFlightUploads.contains(clientMessageId)) {
      debugPrint('[ChatUpload] skip duplicate upload $clientMessageId');
      return;
    }
    _inFlightUploads.add(clientMessageId);

    final attachmentKind = kind.toAttachmentKind();
    final optimistic = ChatMessage(
      id: 'local_$clientMessageId',
      conversationId: conversation.id,
      sender: ChatMessageSender.user,
      clientMessageId: clientMessageId,
      attachment: ChatAttachment(
        kind: attachmentKind,
        url: '',
        fileName: fileName,
        mimeType: mimeType,
        durationSeconds: durationSeconds,
      ),
      localFilePath: filePath,
      sentAt: DateTime.now(),
      createdAt: DateTime.now(),
      deliveryStatus: ChatDeliveryStatus.sending,
      uploadProgress: 0,
    );

    emit(state.copyWith(
      messages: ChatMessageMerger.upsert(state.messages, optimistic),
      uploadingClientIds: {...state.uploadingClientIds, clientMessageId},
      clearFailure: true,
    ));
    _scrollToBottom();

    final result = await _uploadChatAttachmentUseCase(
      ChatUploadRequest(
        kind: kind,
        type: conversation.type,
        conversationId: conversation.id,
        filePath: filePath,
        clientMessageId: clientMessageId,
        fileName: fileName,
        mimeType: mimeType,
        durationSeconds: durationSeconds,
        onProgress: (progress) {
          if (isClosed) return;
          final next = state.messages.map((m) {
            if (m.clientMessageId == clientMessageId) {
              return m.copyWith(uploadProgress: progress);
            }
            return m;
          }).toList();
          emit(state.copyWith(messages: next));
        },
      ),
    );

    _inFlightUploads.remove(clientMessageId);
    final uploading = Set<String>.from(state.uploadingClientIds)
      ..remove(clientMessageId);

    result.fold(
      onFailure: (failure) {
        debugPrint('[ChatUpload] failed $clientMessageId ${failure.message}');
        if (isClosed) return;
        final next = state.messages.map((m) {
          if (m.clientMessageId == clientMessageId) {
            return m.copyWith(
              deliveryStatus: ChatDeliveryStatus.failed,
              failureMessage: failure.message,
              clearUploadProgress: true,
            );
          }
          return m;
        }).toList();
        emit(state.copyWith(messages: next, uploadingClientIds: uploading));
      },
      onSuccess: (message) {
        debugPrint(
          '[ChatUpload] merged REST response id=${message.id} '
          'client=$clientMessageId',
        );
        if (isClosed) return;
        emit(state.copyWith(
          messages: ChatMessageMerger.upsert(state.messages, message),
          uploadingClientIds: uploading,
        ));
      },
    );
  }

  Future<void> _retryUpload(ChatMessage message) async {
    final path = message.localFilePath;
    final clientMessageId = message.clientMessageId;
    final attachment = message.attachment;
    if (path == null || clientMessageId == null || attachment == null) return;

    ChatUploadKind kind;
    switch (attachment.kind) {
      case ChatAttachmentKind.image:
        kind = ChatUploadKind.image;
      case ChatAttachmentKind.video:
        kind = ChatUploadKind.video;
      case ChatAttachmentKind.document:
        kind = ChatUploadKind.document;
      case ChatAttachmentKind.audio:
        kind = ChatUploadKind.audio;
      case ChatAttachmentKind.voice:
        kind = ChatUploadKind.voice;
    }

    await sendAttachment(
      kind: kind,
      filePath: path,
      fileName: attachment.fileName,
      mimeType: attachment.mimeType,
      durationSeconds: attachment.durationSeconds,
      existingClientMessageId: clientMessageId,
    );
  }

  Future<void> startVoiceRecording() async {
    try {
      await _audioPlayer.stop();
      await _voiceRecorder.start();
      emit(state.copyWith(
        isRecording: true,
        recordingElapsed: Duration.zero,
      ));
    } catch (e) {
      debugPrint('[ChatVoice] start failed $e');
      emit(state.copyWith(
        failure: UnknownFailure(message: e.toString()),
      ));
    }
  }

  Future<void> cancelVoiceRecording() async {
    await _voiceRecorder.cancel();
    if (!isClosed) {
      emit(state.copyWith(
        isRecording: false,
        recordingElapsed: Duration.zero,
      ));
    }
  }

  Future<void> stopAndSendVoiceRecording() async {
    final recording = await _voiceRecorder.stop();
    emit(state.copyWith(
      isRecording: false,
      recordingElapsed: Duration.zero,
    ));
    if (recording == null) return;
    await sendAttachment(
      kind: ChatUploadKind.voice,
      filePath: recording.filePath,
      fileName: recording.filePath.split(RegExp(r'[\\/]')).last,
      mimeType: 'audio/mp4',
      durationSeconds: recording.durationSeconds,
    );
  }

  Future<void> toggleAudioPlayback(ChatMessage message) async {
    final attachment = message.attachment;
    if (attachment == null || !attachment.isPlayableAudio) return;
    final url = resolveMediaUrl(attachment.url);
    if (url.isEmpty && message.localFilePath == null) return;
    final playUrl = message.localFilePath ?? url;
    try {
      await _audioPlayer.toggle(message.id, playUrl);
    } catch (e) {
      debugPrint('[ChatAudio] toggle error $e');
    }
  }

  Future<void> seekAudio(Duration position) async {
    await _audioPlayer.seek(position);
  }

  void onAppResumed() {
    debugPrint('[ChatSocket] app resumed');
    _repository.connectRealtime();
    final id = state.conversation?.id;
    if (id != null) {
      _repository.joinConversation(id);
    }
  }

  void onAppPaused() {
    debugPrint('[ChatSocket] app paused');
    final id = state.conversation?.id;
    if (id != null) _stopTyping(id);
  }

  void _scrollToBottom({bool force = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!scrollController.hasClients) return;
      final max = scrollController.position.maxScrollExtent;
      if (!force &&
          scrollController.position.pixels < max - 120 &&
          state.messages.isNotEmpty) {
        // User is reading history — don't yank scroll for incoming.
        // Still scroll for own sends (force from callers when needed).
      }
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  String resolveMediaUrl(String url) {
    if (url.isEmpty) return '';
    return AppRemoteImage.normalizeUrl(url) ?? url;
  }

  @override
  Future<void> close() async {
    final conversationId = state.conversation?.id;
    if (conversationId != null) {
      _stopTyping(conversationId);
      await _repository.leaveConversation(conversationId);
    }
    for (final sub in _subs) {
      await sub.cancel();
    }
    _subs.clear();
    _typingDebounce?.cancel();
    _typingStopTimer?.cancel();
    messageController.removeListener(_onInputChanged);
    scrollController.removeListener(_onScroll);
    messageController.dispose();
    scrollController.dispose();
    await _audioPlayer.stop();
    await _voiceRecorder.cancel();
    // Keep the shared socket alive for other screens; do not disconnect.
    return super.close();
  }
}
