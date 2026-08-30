import 'package:elite_academy/features/chat/domain/entities/chat_conversation.dart';

class ChatConversationModel extends ChatConversation {
  const ChatConversationModel({
    required super.id,
    super.userId,
    super.status,
    super.studentUnreadCount,
    super.supportUnreadCount,
    super.lastMessageAt,
    super.createdAt,
    super.updatedAt,
  });

  factory ChatConversationModel.fromJson(Map<String, dynamic> json) {
    return ChatConversationModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      userId: json['userId']?.toString(),
      status: (json['status'] ?? 'open').toString(),
      studentUnreadCount: _asInt(json['studentUnreadCount']) ?? 0,
      supportUnreadCount: _asInt(json['supportUnreadCount']) ?? 0,
      lastMessageAt: _parseDate(json['lastMessageAt']),
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
    );
  }

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  static DateTime? _parseDate(dynamic raw) {
    if (raw == null) return null;
    return DateTime.tryParse(raw.toString());
  }
}
