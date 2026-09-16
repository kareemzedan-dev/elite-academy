import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/notifications/domain/repositories/notifications_repository.dart';

class GetNotificationsUseCase {
  GetNotificationsUseCase(this._repository);

  final NotificationsRepository _repository;

  Future<Result<NotificationsPage>> call({
    int page = 1,
    int limit = 50,
  }) {
    return _repository.getNotifications(page: page, limit: limit);
  }
}
