import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/authentication/domain/repositories/auth_repository.dart';

class ResendOtpUseCase {
  ResendOtpUseCase(this._repository);
  final AuthRepository _repository;

  Future<Result<void>> call({required String email, required String purpose}) {
    return _repository.resendOtp(email: email, purpose: purpose);
  }
}
