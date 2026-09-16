import 'package:elite_academy/core/utils/mongo_id.dart';
import 'package:elite_academy/features/notifications/domain/entities/notification_category.dart';
import 'package:elite_academy/features/notifications/domain/entities/notification_item.dart';

class NotificationModel extends NotificationItem {
  const NotificationModel({
    required super.id,
    required super.titleKey,
    required super.bodyKey,
    required super.timeLabel,
    required super.category,
    super.isUnread,
    super.type,
    super.relatedEntityType,
    super.relatedEntityId,
    super.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final type = (json['type'] ?? '').toString();
    final createdRaw = json['createdAt']?.toString();
    final createdAt = DateTime.tryParse(createdRaw ?? '');
    final relatedId = extractMongoId(
      json['relatedEntityId'] ?? json['relatedId'],
    );
    return NotificationModel(
      id: extractMongoId(json['_id'] ?? json['id']),
      titleKey: (json['title'] ?? '').toString(),
      bodyKey: (json['message'] ?? json['body'] ?? '').toString(),
      timeLabel: _formatDateTime(createdRaw),
      category: _mapCategory(type),
      isUnread: json['isRead'] != true,
      type: type.isEmpty ? null : type,
      relatedEntityType: json['relatedEntityType']?.toString(),
      relatedEntityId: relatedId.isEmpty ? null : relatedId,
      createdAt: createdAt,
    );
  }

  static NotificationCategory _mapCategory(String type) {
    switch (type) {
      case 'promotion':
        return NotificationCategory.offers;
      case 'payment_reminder':
        return NotificationCategory.wallet;
      case 'order_status':
      case 'quote_ready':
      case 'payment_approved_course':
      case 'admin_order_pending':
      case 'admin_receipt_uploaded':
        return NotificationCategory.orders;
      default:
        return NotificationCategory.orders;
    }
  }

  static String _formatDateTime(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    final dt = DateTime.tryParse(raw)?.toLocal();
    if (dt == null) return raw;
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final y = dt.year.toString();
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$d/$m/$y - $h:$min';
  }
}
