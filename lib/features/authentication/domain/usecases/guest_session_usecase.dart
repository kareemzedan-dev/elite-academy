import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/authentication/domain/entities/auth_session_entity.dart';
import 'package:elite_academy/features/authentication/domain/repositories/auth_repository.dart';

class GuestSessionUseCase {
  GuestSessionUseCase(this._repository);
  final AuthRepository _repository;

  Future<Result<AuthSessionEntity>> call() => _repository.guestSession();
}
