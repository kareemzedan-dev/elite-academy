import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mime/mime.dart';
import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/core/network/api_constants.dart';
import 'package:elite_academy/features/chat/data/datasources/chat_remote_data_source.dart';
import 'package:elite_academy/features/chat/data/models/chat_conversation_model.dart';
import 'package:elite_academy/features/chat/data/models/chat_message_model.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_thread_target.dart';
import 'package:elite_academy/features/chat/domain/repositories/chat_repository.dart';

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  ChatRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<ChatConversationModel> getSupportConversation() async {
    final response = await _client.get(ApiConstants.studentChatConversation);
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    return ChatConversationModel.fromJson(data);
  }

  @override
  Future<ChatConversationModel> ensureInstructorConversation({
    required String instructorId,
    required String courseId,
  }) async {
    final response = await _client.post(
      ApiConstants.studentChatInstructorConversations,
      data: {
        'instructorId': instructorId,
        'courseId': courseId,
      },
    );
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    return ChatConversationModel.fromJson(data);
  }

  @override
  Future<ChatConversationModel> ensureServiceConversation({
    required String orderId,
  }) async {
    final response = await _client.post(
      ApiConstants.studentChatServiceConversations,
      data: {'orderId': orderId},
    );
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    return ChatConversationModel.fromJson(data);
  }

  @override
  Future<List<ChatConversationModel>> listInstructorConversations() async {
    final response =
        await _client.get(ApiConstants.studentChatInstructorConversations);
    return _parseConversationList(response);
  }

  @override
  Future<List<ChatConversationModel>> listServiceConversations() async {
    final response =
        await _client.get(ApiConstants.studentChatServiceConversations);
    return _parseConversationList(response);
  }

  @override
  Future<ChatMessagesPageModel> getMessages({
    required ChatConversationType type,
    String? conversationId,
    String? cursor,
    int limit = 50,
  }) async {
    final query = <String, dynamic>{'limit': limit};
    if (cursor != null && cursor.isNotEmpty) {
      query['cursor'] = cursor;
    }

    final response = await _client.get(
      _messagesPath(type, conversationId),
      queryParameters: query,
    );

    final items = ApiClient.dataAsItems(response);
    final list = (items.isNotEmpty ? items : ApiClient.dataAsList(response))
        .whereType<Map>()
        .map((e) => ChatMessageModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    final data = ApiClient.dataAsMap(response);
    final pagination = data?['pagination'];
    var hasMore = false;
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
    required ChatConversationType type,
    String? conversationId,
    required String message,
    required String clientMessageId,
  }) async {
    debugPrint(
      '[ChatMessage] REST send text type=${type.name} '
      'conversationId=$conversationId clientMessageId=$clientMessageId',
    );
    final response = await _client.post(
      _messagesPath(type, conversationId),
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
    final path = _uploadPath(request);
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
      '[ChatUpload] kind=${request.kind.name} type=${request.type.name} '
      'conversationId=${request.conversationId} '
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
  Future<int> markRead({
    required ChatConversationType type,
    String? conversationId,
    String? upToMessageId,
  }) async {
    debugPrint(
      '[ChatRead] REST markRead type=${type.name} '
      'conversationId=$conversationId upTo=$upToMessageId',
    );
    final response = await _client.patch(
      _readPath(type, conversationId),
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

  List<ChatConversationModel> _parseConversationList(
    Response<dynamic> response,
  ) {
    final items = ApiClient.dataAsItems(response);
    return (items.isNotEmpty ? items : ApiClient.dataAsList(response))
        .whereType<Map>()
        .map(
          (e) => ChatConversationModel.fromJson(Map<String, dynamic>.from(e)),
        )
        .toList();
  }

  String _requireScopedId(ChatConversationType type, String? conversationId) {
    final id = conversationId?.trim() ?? '';
    if (type != ChatConversationType.support && id.isEmpty) {
      throw ArgumentError(
        'conversationId is required for ${type.name} chat REST calls',
      );
    }
    return id;
  }

  String _messagesPath(ChatConversationType type, String? conversationId) {
    switch (type) {
      case ChatConversationType.support:
        return ApiConstants.studentChatMessages;
      case ChatConversationType.instructor:
        return ApiConstants.studentChatInstructorMessages(
          _requireScopedId(type, conversationId),
        );
      case ChatConversationType.service:
        return ApiConstants.studentChatServiceMessages(
          _requireScopedId(type, conversationId),
        );
    }
  }

  String _readPath(ChatConversationType type, String? conversationId) {
    switch (type) {
      case ChatConversationType.support:
        return ApiConstants.studentChatRead;
      case ChatConversationType.instructor:
        return ApiConstants.studentChatInstructorRead(
          _requireScopedId(type, conversationId),
        );
      case ChatConversationType.service:
        return ApiConstants.studentChatServiceRead(
          _requireScopedId(type, conversationId),
        );
    }
  }

  String _uploadPath(ChatUploadRequest request) {
    final type = request.type;
    final id = request.conversationId;
    if (type == ChatConversationType.support) {
      return _supportUploadPath(request.kind);
    }
    final scopedId = _requireScopedId(type, id);
    if (request.kind == ChatUploadKind.voice) {
      return type == ChatConversationType.instructor
          ? ApiConstants.studentChatInstructorVoice(scopedId)
          : ApiConstants.studentChatServiceVoice(scopedId);
    }
    final kind = switch (request.kind) {
      ChatUploadKind.image => 'image',
      ChatUploadKind.video => 'video',
      ChatUploadKind.document => 'document',
      ChatUploadKind.audio => 'audio',
      ChatUploadKind.voice => 'voice',
    };
    return type == ChatConversationType.instructor
        ? ApiConstants.studentChatInstructorAttachment(scopedId, kind)
        : ApiConstants.studentChatServiceAttachment(scopedId, kind);
  }

  String _supportUploadPath(ChatUploadKind kind) {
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
