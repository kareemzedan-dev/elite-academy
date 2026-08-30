import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/authentication/domain/repositories/auth_repository.dart';

class LogoutUseCase {
  LogoutUseCase(this._repository);
  final AuthRepository _repository;

  Future<Result<void>> call() => _repository.logout();
}
