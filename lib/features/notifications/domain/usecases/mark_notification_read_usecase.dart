import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/notifications/domain/repositories/notifications_repository.dart';

class MarkNotificationReadUseCase {
  MarkNotificationReadUseCase(this._repository);

  final NotificationsRepository _repository;

  Future<Result<void>> call(String id) => _repository.markAsRead(id);
}
