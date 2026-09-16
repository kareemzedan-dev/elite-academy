import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/notifications/domain/entities/notification_item.dart';

class NotificationsPage {
  const NotificationsPage({
    required this.items,
    this.hasMore = false,
    this.page = 1,
  });

  final List<NotificationItem> items;
  final bool hasMore;
  final int page;
}

abstract class NotificationsRepository {
  Future<Result<NotificationsPage>> getNotifications({
    int page = 1,
    int limit = 50,
  });

  Future<Result<void>> markAsRead(String id);

  Future<Result<void>> markAllAsRead();

  Future<Result<int>> getUnreadCount();

  Stream<NotificationItem> get notificationNew;
}
