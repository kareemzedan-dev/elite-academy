class ChatConversation {
  const ChatConversation({
    required this.id,
    this.userId,
    this.status = 'open',
    this.studentUnreadCount = 0,
    this.supportUnreadCount = 0,
    this.lastMessageAt,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String? userId;
  final String status;
  final int studentUnreadCount;
  final int supportUnreadCount;
  final DateTime? lastMessageAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ChatConversation copyWith({
    String? id,
    String? userId,
    String? status,
    int? studentUnreadCount,
    int? supportUnreadCount,
    DateTime? lastMessageAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ChatConversation(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      status: status ?? this.status,
      studentUnreadCount: studentUnreadCount ?? this.studentUnreadCount,
      supportUnreadCount: supportUnreadCount ?? this.supportUnreadCount,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
