import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_message.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_thread_target.dart';
import 'package:elite_academy/features/chat/domain/repositories/chat_repository.dart';

class GetChatMessagesUseCase {
  GetChatMessagesUseCase(this._repository);

  final ChatRepository _repository;

  Future<Result<ChatMessagesPage>> call({
    required ChatConversationType type,
    String? conversationId,
    String? cursor,
    int limit = 50,
  }) {
    return _repository.getMessages(
      type: type,
      conversationId: conversationId,
      cursor: cursor,
      limit: limit,
    );
  }
}
