import 'package:elite_academy/features/chat/domain/entities/chat_thread_target.dart';

class ChatConversation {
  const ChatConversation({
    required this.id,
    this.userId,
    this.type = ChatConversationType.support,
    this.status = 'open',
    this.studentUnreadCount = 0,
    this.supportUnreadCount = 0,
    this.instructorUnreadCount = 0,
    this.instructorId,
    this.courseId,
    this.orderId,
    this.serviceId,
    this.instructorName,
    this.instructorAvatarUrl,
    this.courseTitle,
    this.serviceTitle,
    this.preview,
    this.lastMessageAt,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String? userId;
  final ChatConversationType type;
  final String status;
  final int studentUnreadCount;
  final int supportUnreadCount;
  final int instructorUnreadCount;
  final String? instructorId;
  final String? courseId;
  final String? orderId;
  final String? serviceId;
  final String? instructorName;
  final String? instructorAvatarUrl;
  final String? courseTitle;
  final String? serviceTitle;
  final String? preview;
  final DateTime? lastMessageAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ChatThreadTarget get asTarget => ChatThreadTarget(
        type: type,
        conversationId: id,
        instructorId: instructorId,
        courseId: courseId,
        orderId: orderId,
        title: displayTitle,
        subtitle: displaySubtitle,
        avatarUrl: instructorAvatarUrl,
      );

  String get displayTitle {
    switch (type) {
      case ChatConversationType.instructor:
        return (instructorName ?? '').trim();
      case ChatConversationType.service:
        return (serviceTitle ?? '').trim();
      case ChatConversationType.support:
        return '';
    }
  }

  String get displaySubtitle {
    switch (type) {
      case ChatConversationType.instructor:
        return (courseTitle ?? '').trim();
      case ChatConversationType.service:
        return '';
      case ChatConversationType.support:
        return '';
    }
  }

  ChatConversation copyWith({
    String? id,
    String? userId,
    ChatConversationType? type,
    String? status,
    int? studentUnreadCount,
    int? supportUnreadCount,
    int? instructorUnreadCount,
    String? instructorId,
    String? courseId,
    String? orderId,
    String? serviceId,
    String? instructorName,
    String? instructorAvatarUrl,
    String? courseTitle,
    String? serviceTitle,
    String? preview,
    DateTime? lastMessageAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ChatConversation(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      status: status ?? this.status,
      studentUnreadCount: studentUnreadCount ?? this.studentUnreadCount,
      supportUnreadCount: supportUnreadCount ?? this.supportUnreadCount,
      instructorUnreadCount:
          instructorUnreadCount ?? this.instructorUnreadCount,
      instructorId: instructorId ?? this.instructorId,
      courseId: courseId ?? this.courseId,
      orderId: orderId ?? this.orderId,
      serviceId: serviceId ?? this.serviceId,
      instructorName: instructorName ?? this.instructorName,
      instructorAvatarUrl: instructorAvatarUrl ?? this.instructorAvatarUrl,
      courseTitle: courseTitle ?? this.courseTitle,
      serviceTitle: serviceTitle ?? this.serviceTitle,
      preview: preview ?? this.preview,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  ChatConversation mergedWithUpdate(ChatConversation incoming) {
    return copyWith(
      studentUnreadCount: incoming.studentUnreadCount,
      supportUnreadCount: incoming.supportUnreadCount,
      instructorUnreadCount: incoming.instructorUnreadCount,
      preview: incoming.preview ?? preview,
      lastMessageAt: incoming.lastMessageAt ?? lastMessageAt,
      updatedAt: incoming.updatedAt ?? updatedAt,
    );
  }
}

class ChatInbox {
  const ChatInbox({
    this.support,
    this.instructor = const [],
    this.service = const [],
  });

  final ChatConversation? support;
  final List<ChatConversation> instructor;
  final List<ChatConversation> service;

  int get totalUnread =>
      (support?.studentUnreadCount ?? 0) +
      instructor.fold<int>(0, (sum, c) => sum + c.studentUnreadCount) +
      service.fold<int>(0, (sum, c) => sum + c.studentUnreadCount);
}
