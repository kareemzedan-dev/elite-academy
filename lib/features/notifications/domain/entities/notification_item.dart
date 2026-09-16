import 'package:elite_academy/features/notifications/domain/entities/notification_category.dart';

class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.titleKey,
    required this.bodyKey,
    required this.timeLabel,
    required this.category,
    this.isUnread = false,
    this.type,
    this.relatedEntityType,
    this.relatedEntityId,
    this.createdAt,
  });

  final String id;
  final String titleKey;
  final String bodyKey;
  final String timeLabel;
  final NotificationCategory category;
  final bool isUnread;
  final String? type;
  final String? relatedEntityType;
  final String? relatedEntityId;
  final DateTime? createdAt;

  NotificationItem copyWith({
    bool? isUnread,
  }) {
    return NotificationItem(
      id: id,
      titleKey: titleKey,
      bodyKey: bodyKey,
      timeLabel: timeLabel,
      category: category,
      isUnread: isUnread ?? this.isUnread,
      type: type,
      relatedEntityType: relatedEntityType,
      relatedEntityId: relatedEntityId,
      createdAt: createdAt,
    );
  }
}
