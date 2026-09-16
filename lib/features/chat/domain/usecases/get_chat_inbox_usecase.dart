import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_conversation.dart';
import 'package:elite_academy/features/chat/domain/repositories/chat_repository.dart';

class GetChatInboxUseCase {
  GetChatInboxUseCase(this._repository);

  final ChatRepository _repository;

  Future<Result<ChatInbox>> call() => _repository.getInbox();
}
