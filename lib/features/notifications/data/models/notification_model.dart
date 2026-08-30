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
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final type = (json['type'] ?? '').toString();
    final createdAt = json['createdAt']?.toString();
    return NotificationModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      titleKey: (json['title'] ?? '').toString(),
      bodyKey: (json['message'] ?? json['body'] ?? '').toString(),
      timeLabel: _formatDateTime(createdAt),
      category: _mapCategory(type),
      isUnread: json['isRead'] != true,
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
