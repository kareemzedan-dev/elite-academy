import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_message.dart';
import 'package:elite_academy/features/chat/domain/repositories/chat_repository.dart';

class GetChatMessagesUseCase {
  GetChatMessagesUseCase(this._repository);

  final ChatRepository _repository;

  Future<Result<ChatMessagesPage>> call({
    String? cursor,
    int limit = 50,
  }) {
    return _repository.getMessages(cursor: cursor, limit: limit);
  }
}
