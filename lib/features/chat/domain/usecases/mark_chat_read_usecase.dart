import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/chat/domain/repositories/chat_repository.dart';

class MarkChatReadUseCase {
  MarkChatReadUseCase(this._repository);

  final ChatRepository _repository;

  Future<Result<int>> call({String? upToMessageId}) {
    return _repository.markRead(upToMessageId: upToMessageId);
  }
}
