import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/authentication/domain/entities/auth_session_entity.dart';
import 'package:elite_academy/features/authentication/domain/repositories/auth_repository.dart';

class LoginUseCase {
  LoginUseCase(this._repository);
  final AuthRepository _repository;

  Future<Result<AuthSessionEntity>> call({
    required String email,
    required String password,
  }) {
    return _repository.login(email: email, password: password);
  }
}
