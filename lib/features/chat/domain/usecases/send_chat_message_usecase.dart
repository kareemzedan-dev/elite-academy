import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_message.dart';
import 'package:elite_academy/features/chat/domain/repositories/chat_repository.dart';

class SendChatMessageUseCase {
  SendChatMessageUseCase(this._repository);

  final ChatRepository _repository;

  Future<Result<ChatMessage>> call({
    required String message,
    required String clientMessageId,
  }) {
    return _repository.sendMessage(
      message: message,
      clientMessageId: clientMessageId,
    );
  }
}
