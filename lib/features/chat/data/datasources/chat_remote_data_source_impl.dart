import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mime/mime.dart';
import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/core/network/api_constants.dart';
import 'package:elite_academy/features/chat/data/datasources/chat_remote_data_source.dart';
import 'package:elite_academy/features/chat/data/models/chat_conversation_model.dart';
import 'package:elite_academy/features/chat/data/models/chat_message_model.dart';
import 'package:elite_academy/features/chat/domain/repositories/chat_repository.dart';

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  ChatRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<ChatConversationModel> getConversation() async {
    final response = await _client.get(ApiConstants.studentChatConversation);
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    return ChatConversationModel.fromJson(data);
  }

  @override
  Future<ChatMessagesPageModel> getMessages({
    String? cursor,
    int limit = 50,
  }) async {
    final query = <String, dynamic>{'limit': limit};
    if (cursor != null && cursor.isNotEmpty) {
      query['cursor'] = cursor;
    }

    final response = await _client.get(
      ApiConstants.studentChatMessages,
      queryParameters: query,
    );

    final items = ApiClient.dataAsItems(response);
    final list = (items.isNotEmpty
            ? items
            : ApiClient.dataAsList(response))
        .whereType<Map>()
        .map((e) => ChatMessageModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    final data = ApiClient.dataAsMap(response);
    final pagination = data?['pagination'];
    bool hasMore = false;
    String? nextCursor;
    if (pagination is Map) {
      hasMore = pagination['hasMore'] == true;
      nextCursor = pagination['nextCursor']?.toString();
      if (nextCursor != null && nextCursor.isEmpty) nextCursor = null;
      if (pagination['totalPages'] is num && pagination['page'] is num) {
        hasMore =
            (pagination['page'] as num) < (pagination['totalPages'] as num);
      }
    }

    return ChatMessagesPageModel(
      items: list,
      hasMore: hasMore,
      nextCursor: nextCursor,
    );
  }

  @override
  Future<ChatMessageModel> sendMessage({
    required String message,
    required String clientMessageId,
  }) async {
    debugPrint(
      '[ChatMessage] REST send text clientMessageId=$clientMessageId',
    );
    final response = await _client.post(
      ApiConstants.studentChatMessages,
      data: {
        'message': message,
        'clientMessageId': clientMessageId,
      },
    );
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    return ChatMessageModel.fromJson(data);
  }

  @override
  Future<ChatMessageModel> uploadAttachment(ChatUploadRequest request) async {
    final path = _pathForKind(request.kind);
    final fileName =
        request.fileName ?? request.filePath.split(RegExp(r'[\\/]')).last;
    final map = <String, dynamic>{
      'file': await MultipartFile.fromFile(
        request.filePath,
        filename: fileName,
      ),
      'clientMessageId': request.clientMessageId,
    };
    if (request.kind == ChatUploadKind.voice &&
        request.durationSeconds != null) {
      map['durationSeconds'] = request.durationSeconds;
    }

    debugPrint(
      '[ChatUpload] kind=${request.kind.name} '
      'clientMessageId=${request.clientMessageId} file=$fileName '
      'mime=${request.mimeType ?? lookupMimeType(request.filePath)}',
    );

    final formData = FormData.fromMap(map);
    final response = await _client.postMultipart(
      path,
      formData: formData,
      onSendProgress: (sent, total) {
        if (total <= 0) return;
        request.onProgress?.call(sent / total);
      },
    );
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    debugPrint(
      '[ChatUpload] success clientMessageId=${request.clientMessageId} '
      'id=${data['_id']}',
    );
    return ChatMessageModel.fromJson(data);
  }

  @override
  Future<int> markRead({String? upToMessageId}) async {
    debugPrint('[ChatRead] REST markRead upTo=$upToMessageId');
    final response = await _client.patch(
      ApiConstants.studentChatRead,
      data: {
        if (upToMessageId != null && upToMessageId.isNotEmpty)
          'upToMessageId': upToMessageId,
      },
    );
    final data = ApiClient.dataAsMap(response);
    final count = data?['modifiedCount'];
    if (count is int) return count;
    if (count is num) return count.toInt();
    return 0;
  }

  String _pathForKind(ChatUploadKind kind) {
    switch (kind) {
      case ChatUploadKind.image:
        return ApiConstants.studentChatAttachmentImage;
      case ChatUploadKind.video:
        return ApiConstants.studentChatAttachmentVideo;
      case ChatUploadKind.document:
        return ApiConstants.studentChatAttachmentDocument;
      case ChatUploadKind.audio:
        return ApiConstants.studentChatAttachmentAudio;
      case ChatUploadKind.voice:
        return ApiConstants.studentChatVoice;
    }
  }
}
