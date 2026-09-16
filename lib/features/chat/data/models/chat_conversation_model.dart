import 'package:elite_academy/core/utils/mongo_id.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_conversation.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_thread_target.dart';

class ChatConversationModel extends ChatConversation {
  const ChatConversationModel({
    required super.id,
    super.userId,
    super.type,
    super.status,
    super.studentUnreadCount,
    super.supportUnreadCount,
    super.instructorUnreadCount,
    super.instructorId,
    super.courseId,
    super.orderId,
    super.serviceId,
    super.instructorName,
    super.instructorAvatarUrl,
    super.courseTitle,
    super.serviceTitle,
    super.preview,
    super.lastMessageAt,
    super.createdAt,
    super.updatedAt,
  });

  factory ChatConversationModel.fromJson(Map<String, dynamic> json) {
    final instructor = _asMap(json['instructor']) ??
        _asMap(json['instructorId']);
    final course = _asMap(json['course']) ?? _asMap(json['courseId']);
    final service = _asMap(json['service']) ?? _asMap(json['serviceId']);
    final lastMessage = _asMap(json['lastMessage']);

    return ChatConversationModel(
      id: extractMongoId(
        json['_id'] ?? json['id'] ?? json['conversationId'],
      ),
      userId: _optionalId(json['userId']),
      type: ChatConversationTypeX.parse(json['type']?.toString()),
      status: (json['status'] ?? 'open').toString(),
      studentUnreadCount: _asInt(json['studentUnreadCount']) ?? 0,
      supportUnreadCount: _asInt(json['supportUnreadCount']) ?? 0,
      instructorUnreadCount: _asInt(json['instructorUnreadCount']) ?? 0,
      instructorId: _optionalId(json['instructorId'] ?? instructor),
      courseId: _optionalId(json['courseId'] ?? course),
      orderId: _optionalId(json['orderId']),
      serviceId: _optionalId(json['serviceId'] ?? service),
      instructorName: _firstNonEmpty([
        instructor?['fullName']?.toString(),
        instructor?['name']?.toString(),
      ]),
      instructorAvatarUrl: _firstNonEmpty([
        instructor?['avatarUrl']?.toString(),
      ]),
      courseTitle: _firstNonEmpty([
        course?['title']?.toString(),
        json['courseTitle']?.toString(),
      ]),
      serviceTitle: _firstNonEmpty([
        service?['title']?.toString(),
        service?['name']?.toString(),
        json['serviceTitle']?.toString(),
      ]),
      preview: _firstNonEmpty([
        json['preview']?.toString(),
        json['lastMessagePreview']?.toString(),
        lastMessage?['message']?.toString(),
        lastMessage?['text']?.toString(),
      ]),
      lastMessageAt: _parseDate(json['lastMessageAt']),
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
    );
  }

  static Map<String, dynamic>? _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }

  static String? _optionalId(dynamic value) {
    final id = extractMongoId(value);
    return id.isEmpty ? null : id;
  }

  static String? _firstNonEmpty(List<String?> values) {
    for (final value in values) {
      final trimmed = value?.trim();
      if (trimmed != null && trimmed.isNotEmpty && trimmed != 'null') {
        return trimmed;
      }
    }
    return null;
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
