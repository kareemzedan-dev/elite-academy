import 'package:elite_academy/features/chat/data/models/chat_conversation_model.dart';
import 'package:elite_academy/features/chat/data/models/chat_message_model.dart';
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
  Future<ChatConversationModel> getConversation();

  Future<ChatMessagesPageModel> getMessages({
    String? cursor,
    int limit = 50,
  });

  Future<ChatMessageModel> sendMessage({
    required String message,
    required String clientMessageId,
  });

  Future<ChatMessageModel> uploadAttachment(ChatUploadRequest request);

  Future<int> markRead({String? upToMessageId});
}
