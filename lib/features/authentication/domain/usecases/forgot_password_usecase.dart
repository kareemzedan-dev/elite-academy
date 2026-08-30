import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/authentication/domain/repositories/auth_repository.dart';

class ForgotPasswordUseCase {
  ForgotPasswordUseCase(this._repository);
  final AuthRepository _repository;

  Future<Result<void>> call({required String email}) {
    return _repository.forgotPassword(email: email);
  }
}
