import 'package:elite_academy/features/notifications/domain/entities/notification_category.dart';

class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.titleKey,
    required this.bodyKey,
    required this.timeLabel,
    required this.category,
    this.isUnread = false,
  });

  final String id;
  final String titleKey;
  final String bodyKey;
  final String timeLabel;
  final NotificationCategory category;
  final bool isUnread;
}
