import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_conversation.dart';
import 'package:elite_academy/features/chat/domain/repositories/chat_repository.dart';

class EnsureChatConversationUseCase {
  EnsureChatConversationUseCase(this._repository);

  final ChatRepository _repository;

  Future<Result<ChatConversation>> call() =>
      _repository.ensureSupportConversation();
}
