import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_message.dart';
import 'package:elite_academy/features/chat/domain/repositories/chat_repository.dart';

class UploadChatAttachmentUseCase {
  UploadChatAttachmentUseCase(this._repository);

  final ChatRepository _repository;

  Future<Result<ChatMessage>> call(ChatUploadRequest request) {
    return _repository.uploadAttachment(request);
  }
}
