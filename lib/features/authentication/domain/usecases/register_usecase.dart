import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/authentication/domain/repositories/auth_repository.dart';

class RegisterUseCase {
  RegisterUseCase(this._repository);
  final AuthRepository _repository;

  Future<Result<void>> call({
    required String fullName,
    required String email,
    required String phoneCountryCode,
    required String phoneNumber,
    required String password,
    required String confirmPassword,
    required bool agreedToTerms,
  }) {
    return _repository.register(
      fullName: fullName,
      email: email,
      phoneCountryCode: phoneCountryCode,
      phoneNumber: phoneNumber,
      password: password,
      confirmPassword: confirmPassword,
      agreedToTerms: agreedToTerms,
    );
  }
}
