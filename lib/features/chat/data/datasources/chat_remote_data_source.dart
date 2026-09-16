import 'package:elite_academy/features/chat/data/models/chat_conversation_model.dart';
import 'package:elite_academy/features/chat/data/models/chat_message_model.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_thread_target.dart';
import 'package:elite_academy/features/chat/domain/repositories/chat_repository.dart';

class ChatMessagesPageModel {
  const ChatMessagesPageModel({
    required this.items,
    this.hasMore = false,
    this.nextCursor,
  });

  final List<ChatMessageModel> items;
  final bool hasMore;
  final String? nextCursor;
}

abstract class ChatRemoteDataSource {
  Future<ChatConversationModel> getSupportConversation();

  Future<ChatConversationModel> ensureInstructorConversation({
    required String instructorId,
    required String courseId,
  });

  Future<ChatConversationModel> ensureServiceConversation({
    required String orderId,
  });

  Future<List<ChatConversationModel>> listInstructorConversations();

  Future<List<ChatConversationModel>> listServiceConversations();

  Future<ChatMessagesPageModel> getMessages({
    required ChatConversationType type,
    String? conversationId,
    String? cursor,
    int limit = 50,
  });

  Future<ChatMessageModel> sendMessage({
    required ChatConversationType type,
    String? conversationId,
    required String message,
    required String clientMessageId,
  });

  Future<ChatMessageModel> uploadAttachment(ChatUploadRequest request);

  Future<int> markRead({
    required ChatConversationType type,
    String? conversationId,
    String? upToMessageId,
  });
}
