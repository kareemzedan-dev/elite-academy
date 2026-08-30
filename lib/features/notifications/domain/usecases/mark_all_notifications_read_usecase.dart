import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/notifications/domain/repositories/notifications_repository.dart';

class MarkAllNotificationsReadUseCase {
  MarkAllNotificationsReadUseCase(this._repository);

  final NotificationsRepository _repository;

  Future<Result<void>> call() => _repository.markAllAsRead();
}
