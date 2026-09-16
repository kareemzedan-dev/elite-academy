import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/core/network/api_constants.dart';
import 'package:elite_academy/core/network/token_storage.dart';
import 'package:elite_academy/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:elite_academy/features/notifications/data/models/notification_model.dart';

class NotificationsRemoteDataSourceImpl
    implements NotificationsRemoteDataSource {
  NotificationsRemoteDataSourceImpl(this._client, this._tokenStorage);

  final ApiClient _client;
  final TokenStorage _tokenStorage;

  String get _role {
    final role = _tokenStorage.role;
    if (role == 'instructor' || role == 'admin') return role;
    return 'student';
  }

  String get _listPath {
    switch (_role) {
      case 'instructor':
        return ApiConstants.instructorNotifications;
      case 'admin':
        return ApiConstants.adminNotifications;
      default:
        return ApiConstants.studentNotifications;
    }
  }

  String get _unreadPath {
    switch (_role) {
      case 'instructor':
        return ApiConstants.instructorNotificationsUnreadCount;
      case 'admin':
        return ApiConstants.adminNotificationsUnreadCount;
      default:
        return ApiConstants.studentNotificationsUnreadCount;
    }
  }

  String get _readAllPath {
    switch (_role) {
      case 'instructor':
        return ApiConstants.instructorNotificationsReadAll;
      case 'admin':
        return ApiConstants.adminNotificationsReadAll;
      default:
        return ApiConstants.studentNotificationsReadAll;
    }
  }

  String _readPath(String id) {
    switch (_role) {
      case 'instructor':
        return ApiConstants.instructorNotificationRead(id);
      case 'admin':
        return ApiConstants.adminNotificationRead(id);
      default:
        return ApiConstants.studentNotificationRead(id);
    }
  }

  @override
  Future<NotificationsPageModel> getNotifications({
    int page = 1,
    int limit = 50,
  }) async {
    final response = await _client.get(
      _listPath,
      queryParameters: {'page': page, 'limit': limit},
    );
    final items = ApiClient.dataAsItems(response);
    final list = items
        .whereType<Map>()
        .map((e) => NotificationModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    final data = ApiClient.dataAsMap(response);
    final pagination = data?['pagination'];
    var hasMore = list.length >= limit;
    if (pagination is Map) {
      if (pagination['hasMore'] is bool) {
        hasMore = pagination['hasMore'] == true;
      } else if (pagination['totalPages'] is num && pagination['page'] is num) {
        hasMore =
            (pagination['page'] as num) < (pagination['totalPages'] as num);
      }
    }

    return NotificationsPageModel(
      items: list,
      hasMore: hasMore,
      page: page,
    );
  }

  @override
  Future<void> markAsRead(String id) async {
    await _client.patch(_readPath(id));
  }

  @override
  Future<void> markAllAsRead() async {
    await _client.patch(_readAllPath);
  }

  @override
  Future<int> getUnreadCount() async {
    final response = await _client.get(_unreadPath);
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    final count = data['count'] ?? data['unreadCount'];
    if (count is int) return count;
    if (count is num) return count.toInt();
    return 0;
  }
}
