import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/notifications/domain/entities/notification_item.dart';

abstract class NotificationsRepository {
  Future<Result<List<NotificationItem>>> getNotifications({
    int page = 1,
    int limit = 50,
  });

  Future<Result<void>> markAsRead(String id);

  Future<Result<void>> markAllAsRead();

  Future<Result<int>> getUnreadCount();
}
