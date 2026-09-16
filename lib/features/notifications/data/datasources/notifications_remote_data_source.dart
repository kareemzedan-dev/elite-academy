import 'package:elite_academy/features/notifications/data/models/notification_model.dart';

class NotificationsPageModel {
  const NotificationsPageModel({
    required this.items,
    this.hasMore = false,
    this.page = 1,
  });

  final List<NotificationModel> items;
  final bool hasMore;
  final int page;
}

abstract class NotificationsRemoteDataSource {
  Future<NotificationsPageModel> getNotifications({
    int page = 1,
    int limit = 50,
  });

  Future<void> markAsRead(String id);

  Future<void> markAllAsRead();

  Future<int> getUnreadCount();
}
