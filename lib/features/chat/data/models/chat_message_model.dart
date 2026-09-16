import 'package:elite_academy/features/chat/domain/entities/chat_attachment.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_message.dart';

class ChatAttachmentModel extends ChatAttachment {
  const ChatAttachmentModel({
    required super.kind,
    required super.url,
    super.fileName,
    super.fileSizeKB,
    super.mimeType,
    super.durationSeconds,
  });

  factory ChatAttachmentModel.fromJson(Map<String, dynamic> json) {
    return ChatAttachmentModel(
      kind: _parseKind(json['kind']?.toString()),
      url: (json['url'] ?? '').toString(),
      fileName: json['fileName']?.toString(),
      fileSizeKB: _asInt(json['fileSizeKB']),
      mimeType: json['mimeType']?.toString(),
      durationSeconds: _asDouble(json['durationSeconds']),
    );
  }

  static ChatAttachmentKind _parseKind(String? raw) {
    switch (raw) {
      case 'image':
        return ChatAttachmentKind.image;
      case 'video':
        return ChatAttachmentKind.video;
      case 'document':
        return ChatAttachmentKind.document;
      case 'audio':
        return ChatAttachmentKind.audio;
      case 'voice':
        return ChatAttachmentKind.voice;
      default:
        return ChatAttachmentKind.document;
    }
  }

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  static double? _asDouble(dynamic value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '');
  }
}

class ChatMessageModel extends ChatMessage {
  const ChatMessageModel({
    required super.id,
    super.conversationId,
    required super.sender,
    super.senderId,
    super.text,
    super.attachment,
    super.clientMessageId,
    super.isRead,
    super.deliveredAt,
    super.readAt,
    super.sentAt,
    super.createdAt,
    super.updatedAt,
    super.deliveryStatus,
    super.uploadProgress,
    super.localFilePath,
    super.failureMessage,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    final senderType = (json['senderType'] ?? '').toString().toLowerCase();
    final attachmentRaw = json['attachment'];
    ChatAttachmentModel? attachment;
    if (attachmentRaw is Map) {
      attachment = ChatAttachmentModel.fromJson(
        Map<String, dynamic>.from(attachmentRaw),
      );
    }

    final deliveredAt = _parseDate(json['deliveredAt']);
    final readAt = _parseDate(json['readAt']);
    final isRead = json['isRead'] == true || readAt != null;

    ChatDeliveryStatus status = ChatDeliveryStatus.sent;
    if (isRead || readAt != null) {
      status = ChatDeliveryStatus.seen;
    } else if (deliveredAt != null) {
      status = ChatDeliveryStatus.delivered;
    }

    final textRaw = json['message'] ?? json['text'];
    final text = textRaw == null ? null : textRaw.toString();

    return ChatMessageModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      conversationId: json['conversationId']?.toString(),
      sender: switch (senderType) {
        'support' => ChatMessageSender.support,
        'instructor' => ChatMessageSender.instructor,
        _ => ChatMessageSender.user,
      },
      senderId: json['senderId']?.toString(),
      text: text,
      attachment: attachment,
      clientMessageId: json['clientMessageId']?.toString(),
      isRead: isRead,
      deliveredAt: deliveredAt,
      readAt: readAt,
      sentAt: _parseDate(json['sentAt']),
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
      deliveryStatus: status,
    );
  }

  static DateTime? _parseDate(dynamic raw) {
    if (raw == null) return null;
    return DateTime.tryParse(raw.toString());
  }
}
