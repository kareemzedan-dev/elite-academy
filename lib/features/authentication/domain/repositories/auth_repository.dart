import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/authentication/domain/entities/auth_session_entity.dart';
import 'package:elite_academy/features/authentication/domain/entities/user_entity.dart';

abstract class AuthRepository {
  Future<Result<AuthSessionEntity>> login({
    required String email,
    required String password,
  });

  Future<Result<void>> register({
    required String fullName,
    required String email,
    required String phoneCountryCode,
    required String phoneNumber,
    required String password,
    required String confirmPassword,
    required bool agreedToTerms,
  });

  Future<Result<AuthSessionEntity>> guestSession();

  Future<Result<void>> logout();

  Future<Result<void>> forgotPassword({required String email});

  Future<Result<OtpVerificationResultEntity>> verifyOtp({
    required String email,
    required String code,
  });

  Future<Result<void>> resendOtp({required String email});

  Future<Result<void>> resetPassword({
    required String resetToken,
    required String newPassword,
  });

  Future<Result<UserEntity>> getCurrentUser();
}
