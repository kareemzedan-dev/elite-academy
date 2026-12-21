import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/authentication/domain/entities/auth_session_entity.dart';
import 'package:elite_academy/features/authentication/domain/repositories/auth_repository.dart';

class VerifyOtpUseCase {
  VerifyOtpUseCase(this._repository);
  final AuthRepository _repository;

  Future<Result<OtpVerificationResultEntity>> call({
    required String email,
    required String code,
    required String purpose,
  }) {
    return _repository.verifyOtp(email: email, code: code, purpose: purpose);
  }
}
