import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/core/network/api_constants.dart';
import 'package:elite_academy/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:elite_academy/features/notifications/data/models/notification_model.dart';

class NotificationsRemoteDataSourceImpl
    implements NotificationsRemoteDataSource {
  NotificationsRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<List<NotificationModel>> getNotifications({
    int page = 1,
    int limit = 50,
  }) async {
    final response = await _client.get(
      ApiConstants.studentNotifications,
      queryParameters: {'page': page, 'limit': limit},
    );
    final items = ApiClient.dataAsItems(response);
    return items
        .whereType<Map>()
        .map((e) => NotificationModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  Future<void> markAsRead(String id) async {
    await _client.patch(ApiConstants.studentNotificationRead(id));
  }

  @override
  Future<void> markAllAsRead() async {
    await _client.patch(ApiConstants.studentNotificationsReadAll);
  }

  @override
  Future<int> getUnreadCount() async {
    final response =
        await _client.get(ApiConstants.studentNotificationsUnreadCount);
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    return (data['count'] as num?)?.toInt() ?? 0;
  }
}
