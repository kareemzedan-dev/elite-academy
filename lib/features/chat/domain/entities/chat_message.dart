import 'package:elite_academy/features/chat/domain/entities/chat_attachment.dart';

enum ChatMessageSender { user, support, instructor }

/// Local + server delivery lifecycle for a chat bubble.
enum ChatDeliveryStatus { sending, sent, delivered, seen, failed }

class ChatMessage {
  const ChatMessage({
    required this.id,
    this.conversationId,
    required this.sender,
    this.senderId,
    this.text,
    this.attachment,
    this.clientMessageId,
    this.isRead = false,
    this.deliveredAt,
    this.readAt,
    this.sentAt,
    this.createdAt,
    this.updatedAt,
    this.deliveryStatus = ChatDeliveryStatus.sent,
    this.uploadProgress,
    this.localFilePath,
    this.failureMessage,
  });

  final String id;
  final String? conversationId;
  final ChatMessageSender sender;
  final String? senderId;
  final String? text;
  final ChatAttachment? attachment;
  final String? clientMessageId;
  final bool isRead;
  final DateTime? deliveredAt;
  final DateTime? readAt;
  final DateTime? sentAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final ChatDeliveryStatus deliveryStatus;
  final double? uploadProgress;
  final String? localFilePath;
  final String? failureMessage;

  bool get isFromUser => sender == ChatMessageSender.user;
  bool get hasText => text != null && text!.trim().isNotEmpty;
  bool get hasAttachment => attachment != null;
  bool get isOptimistic =>
      deliveryStatus == ChatDeliveryStatus.sending ||
      id.startsWith('local_');

  String get timeLabel {
    final dt = (sentAt ?? createdAt)?.toLocal();
    if (dt == null) return '';
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  ChatMessage copyWith({
    String? id,
    String? conversationId,
    ChatMessageSender? sender,
    String? senderId,
    String? text,
    ChatAttachment? attachment,
    String? clientMessageId,
    bool? isRead,
    DateTime? deliveredAt,
    DateTime? readAt,
    DateTime? sentAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    ChatDeliveryStatus? deliveryStatus,
    double? uploadProgress,
    String? localFilePath,
    String? failureMessage,
    bool clearFailure = false,
    bool clearUploadProgress = false,
    bool clearLocalFilePath = false,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      sender: sender ?? this.sender,
      senderId: senderId ?? this.senderId,
      text: text ?? this.text,
      attachment: attachment ?? this.attachment,
      clientMessageId: clientMessageId ?? this.clientMessageId,
      isRead: isRead ?? this.isRead,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      readAt: readAt ?? this.readAt,
      sentAt: sentAt ?? this.sentAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deliveryStatus: deliveryStatus ?? this.deliveryStatus,
      uploadProgress:
          clearUploadProgress ? null : (uploadProgress ?? this.uploadProgress),
      localFilePath:
          clearLocalFilePath ? null : (localFilePath ?? this.localFilePath),
      failureMessage:
          clearFailure ? null : (failureMessage ?? this.failureMessage),
    );
  }
}

class ChatMessagesPage {
  const ChatMessagesPage({
    required this.items,
    this.hasMore = false,
    this.nextCursor,
  });

  final List<ChatMessage> items;
  final bool hasMore;
  final String? nextCursor;
}
