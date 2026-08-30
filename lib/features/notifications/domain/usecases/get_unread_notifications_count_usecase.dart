import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/notifications/domain/repositories/notifications_repository.dart';

class GetUnreadNotificationsCountUseCase {
  GetUnreadNotificationsCountUseCase(this._repository);

  final NotificationsRepository _repository;

  Future<Result<int>> call() => _repository.getUnreadCount();
}
