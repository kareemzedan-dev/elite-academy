import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_thread_target.dart';
import 'package:elite_academy/features/chat/domain/repositories/chat_repository.dart';

class MarkChatReadUseCase {
  MarkChatReadUseCase(this._repository);

  final ChatRepository _repository;

  Future<Result<int>> call({
    required ChatConversationType type,
    String? conversationId,
    String? upToMessageId,
  }) {
    return _repository.markRead(
      type: type,
      conversationId: conversationId,
      upToMessageId: upToMessageId,
    );
  }
}
