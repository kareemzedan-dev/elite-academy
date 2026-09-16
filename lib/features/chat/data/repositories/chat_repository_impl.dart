import 'package:flutter/foundation.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/features/chat/data/datasources/chat_remote_data_source.dart';
import 'package:elite_academy/features/chat/data/datasources/chat_socket_data_source.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_conversation.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_message.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_thread_target.dart';
import 'package:elite_academy/features/chat/domain/repositories/chat_repository.dart';

class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl({
    required ChatRemoteDataSource remote,
    required ChatSocketDataSource socket,
  })  : _remote = remote,
        _socket = socket;

  final ChatRemoteDataSource _remote;
  final ChatSocketDataSource _socket;

  @override
  Future<Result<ChatConversation>> ensureSupportConversation() async {
    try {
      return Success(await _remote.getSupportConversation());
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<ChatConversation>> ensureInstructorConversation({
    required String instructorId,
    required String courseId,
  }) async {
    try {
      return Success(
        await _remote.ensureInstructorConversation(
          instructorId: instructorId,
          courseId: courseId,
        ),
      );
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<ChatConversation>> ensureServiceConversation({
    required String orderId,
  }) async {
    try {
      return Success(
        await _remote.ensureServiceConversation(orderId: orderId),
      );
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<ChatInbox>> getInbox() async {
    try {
      ChatConversation? support;
      try {
        support = await _remote.getSupportConversation();
      } on ApiException catch (e) {
        debugPrint('[ChatInbox] support conversation unavailable: ${e.failure}');
      }

      final instructor = (await _remote.listInstructorConversations())
          .map((c) => c.copyWith(type: ChatConversationType.instructor))
          .toList();
      final service = (await _remote.listServiceConversations())
          .map((c) => c.copyWith(type: ChatConversationType.service))
          .toList();
      return Success(
        ChatInbox(
          support: support?.copyWith(type: ChatConversationType.support),
          instructor: instructor,
          service: service,
        ),
      );
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<ChatMessagesPage>> getMessages({
    required ChatConversationType type,
    String? conversationId,
    String? cursor,
    int limit = 50,
  }) async {
    try {
      final page = await _remote.getMessages(
        type: type,
        conversationId: conversationId,
        cursor: cursor,
        limit: limit,
      );
      return Success(
        ChatMessagesPage(
          items: page.items,
          hasMore: page.hasMore,
          nextCursor: page.nextCursor,
        ),
      );
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<ChatMessage>> sendMessage({
    required ChatConversationType type,
    String? conversationId,
    required String message,
    required String clientMessageId,
  }) async {
    try {
      return Success(
        await _remote.sendMessage(
          type: type,
          conversationId: conversationId,
          message: message,
          clientMessageId: clientMessageId,
        ),
      );
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<ChatMessage>> uploadAttachment(ChatUploadRequest request) async {
    try {
      return Success(await _remote.uploadAttachment(request));
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<int>> markRead({
    required ChatConversationType type,
    String? conversationId,
    String? upToMessageId,
  }) async {
    try {
      return Success(
        await _remote.markRead(
          type: type,
          conversationId: conversationId,
          upToMessageId: upToMessageId,
        ),
      );
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<void> connectRealtime() => _socket.connect();

  @override
  Future<void> disconnectRealtime() => _socket.disconnect();

  @override
  Future<void> joinConversation(String conversationId) async {
    _socket.joinConversation(conversationId);
  }

  @override
  Future<void> leaveConversation(String conversationId) async {
    _socket.leaveConversation(conversationId);
  }

  @override
  void sendTextRealtime({
    required String conversationId,
    required String message,
    required String clientMessageId,
  }) {
    _socket.sendText(
      conversationId: conversationId,
      message: message,
      clientMessageId: clientMessageId,
    );
  }

  @override
  void emitTypingStart(String conversationId) =>
      _socket.emitTypingStart(conversationId);

  @override
  void emitTypingStop(String conversationId) =>
      _socket.emitTypingStop(conversationId);

  @override
  void emitMessageSeen({
    required String conversationId,
    String? upToMessageId,
  }) {
    _socket.emitMessageSeen(
      conversationId: conversationId,
      upToMessageId: upToMessageId,
    );
  }

  @override
  bool get isRealtimeConnected => _socket.isConnected;

  @override
  Stream<bool> get connectionChanges => _socket.connectionChanges;

  @override
  Stream<ChatMessage> get messageNew => _socket.messageNew;

  @override
  Stream<ChatMessageFailedEvent> get messageFailed => _socket.messageFailed;

  @override
  Stream<ChatDeliveryEvent> get messageDelivered => _socket.messageDelivered;

  @override
  Stream<ChatSeenEvent> get messageSeen => _socket.messageSeen;

  @override
  Stream<ChatTypingEvent> get typingEvents => _socket.typingEvents;

  @override
  Stream<ChatConversation> get conversationUpdated =>
      _socket.conversationUpdated;

  @override
  Stream<void> get reconnectHooks => _socket.reconnectHooks;
}
