import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_message.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_thread_target.dart';
import 'package:elite_academy/features/chat/domain/repositories/chat_repository.dart';

class SendChatMessageUseCase {
  SendChatMessageUseCase(this._repository);

  final ChatRepository _repository;

  Future<Result<ChatMessage>> call({
    required ChatConversationType type,
    String? conversationId,
    required String message,
    required String clientMessageId,
  }) {
    return _repository.sendMessage(
      type: type,
      conversationId: conversationId,
      message: message,
      clientMessageId: clientMessageId,
    );
  }
}
