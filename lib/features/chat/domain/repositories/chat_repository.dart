import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_attachment.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_conversation.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_message.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_thread_target.dart';

enum ChatUploadKind { image, video, document, audio, voice }

class ChatUploadRequest {
  const ChatUploadRequest({
    required this.kind,
    required this.filePath,
    required this.clientMessageId,
    this.type = ChatConversationType.support,
    this.conversationId,
    this.fileName,
    this.mimeType,
    this.durationSeconds,
    this.onProgress,
  });

  final ChatUploadKind kind;
  final ChatConversationType type;
  final String? conversationId;
  final String filePath;
  final String clientMessageId;
  final String? fileName;
  final String? mimeType;
  final double? durationSeconds;
  final void Function(double progress)? onProgress;
}

class ChatMessageFailedEvent {
  const ChatMessageFailedEvent({
    required this.clientMessageId,
    this.error,
    this.messageId,
  });

  final String clientMessageId;
  final String? error;
  final String? messageId;
}

class ChatDeliveryEvent {
  const ChatDeliveryEvent({
    this.messageId,
    this.clientMessageId,
    this.conversationId,
    this.deliveredAt,
  });

  final String? messageId;
  final String? clientMessageId;
  final String? conversationId;
  final DateTime? deliveredAt;
}

class ChatSeenEvent {
  const ChatSeenEvent({
    this.conversationId,
    this.upToMessageId,
    this.readAt,
    this.messageIds = const [],
  });

  final String? conversationId;
  final String? upToMessageId;
  final DateTime? readAt;
  final List<String> messageIds;
}

class ChatTypingEvent {
  const ChatTypingEvent({
    required this.conversationId,
    required this.isTyping,
    this.senderType,
  });

  final String conversationId;
  final bool isTyping;
  final String? senderType;
}

abstract class ChatRepository {
  Future<Result<ChatConversation>> ensureSupportConversation();

  Future<Result<ChatConversation>> ensureInstructorConversation({
    required String instructorId,
    required String courseId,
  });

  Future<Result<ChatConversation>> ensureServiceConversation({
    required String orderId,
  });

  Future<Result<ChatInbox>> getInbox();

  Future<Result<ChatMessagesPage>> getMessages({
    required ChatConversationType type,
    String? conversationId,
    String? cursor,
    int limit = 50,
  });

  Future<Result<ChatMessage>> sendMessage({
    required ChatConversationType type,
    String? conversationId,
    required String message,
    required String clientMessageId,
  });

  Future<Result<ChatMessage>> uploadAttachment(ChatUploadRequest request);

  Future<Result<int>> markRead({
    required ChatConversationType type,
    String? conversationId,
    String? upToMessageId,
  });

  Future<void> connectRealtime();

  Future<void> disconnectRealtime();

  Future<void> joinConversation(String conversationId);

  Future<void> leaveConversation(String conversationId);

  void sendTextRealtime({
    required String conversationId,
    required String message,
    required String clientMessageId,
  });

  void emitTypingStart(String conversationId);

  void emitTypingStop(String conversationId);

  void emitMessageSeen({
    required String conversationId,
    String? upToMessageId,
  });

  bool get isRealtimeConnected;

  Stream<bool> get connectionChanges;

  Stream<ChatMessage> get messageNew;

  Stream<ChatMessageFailedEvent> get messageFailed;

  Stream<ChatDeliveryEvent> get messageDelivered;

  Stream<ChatSeenEvent> get messageSeen;

  Stream<ChatTypingEvent> get typingEvents;

  Stream<ChatConversation> get conversationUpdated;

  Stream<void> get reconnectHooks;
}

extension ChatUploadKindX on ChatUploadKind {
  ChatAttachmentKind toAttachmentKind() {
    switch (this) {
      case ChatUploadKind.image:
        return ChatAttachmentKind.image;
      case ChatUploadKind.video:
        return ChatAttachmentKind.video;
      case ChatUploadKind.document:
        return ChatAttachmentKind.document;
      case ChatUploadKind.audio:
        return ChatAttachmentKind.audio;
      case ChatUploadKind.voice:
        return ChatAttachmentKind.voice;
    }
  }
}
