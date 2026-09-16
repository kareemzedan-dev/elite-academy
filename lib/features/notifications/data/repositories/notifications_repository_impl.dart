import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/features/chat/data/datasources/chat_socket_data_source.dart';
import 'package:elite_academy/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:elite_academy/features/notifications/domain/entities/notification_item.dart';
import 'package:elite_academy/features/notifications/domain/repositories/notifications_repository.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  NotificationsRepositoryImpl({
    required NotificationsRemoteDataSource remote,
    required ChatSocketDataSource socket,
  })  : _remote = remote,
        _socket = socket;

  final NotificationsRemoteDataSource _remote;
  final ChatSocketDataSource _socket;

  @override
  Future<Result<NotificationsPage>> getNotifications({
    int page = 1,
    int limit = 50,
  }) async {
    try {
      final result = await _remote.getNotifications(page: page, limit: limit);
      return Success(
        NotificationsPage(
          items: result.items,
          hasMore: result.hasMore,
          page: result.page,
        ),
      );
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<void>> markAsRead(String id) async {
    try {
      await _remote.markAsRead(id);
      return const Success(null);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<void>> markAllAsRead() async {
    try {
      await _remote.markAllAsRead();
      return const Success(null);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<int>> getUnreadCount() async {
    try {
      return Success(await _remote.getUnreadCount());
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Stream<NotificationItem> get notificationNew => _socket.notificationNew;
}
