enum ChatConversationType { support, instructor, service }

extension ChatConversationTypeX on ChatConversationType {
  String get apiValue => name;

  static ChatConversationType parse(String? raw) {
    switch ((raw ?? '').trim().toLowerCase()) {
      case 'instructor':
        return ChatConversationType.instructor;
      case 'service':
        return ChatConversationType.service;
      default:
        return ChatConversationType.support;
    }
  }
}

/// REST + socket targeting for one student chat thread.
class ChatThreadTarget {
  const ChatThreadTarget({
    required this.type,
    this.conversationId,
    this.instructorId,
    this.courseId,
    this.orderId,
    this.title,
    this.subtitle,
    this.avatarUrl,
  });

  const ChatThreadTarget.support({
    this.title,
    this.subtitle,
    this.avatarUrl,
  })  : type = ChatConversationType.support,
        conversationId = null,
        instructorId = null,
        courseId = null,
        orderId = null;

  final ChatConversationType type;
  final String? conversationId;
  final String? instructorId;
  final String? courseId;
  final String? orderId;
  final String? title;
  final String? subtitle;
  final String? avatarUrl;

  ChatThreadTarget copyWith({
    String? conversationId,
    String? title,
    String? subtitle,
    String? avatarUrl,
  }) {
    return ChatThreadTarget(
      type: type,
      conversationId: conversationId ?? this.conversationId,
      instructorId: instructorId,
      courseId: courseId,
      orderId: orderId,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}
