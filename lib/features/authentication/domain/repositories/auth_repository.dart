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
    String? phoneCountryCode,
    String? phoneNumber,
    required String password,
    required String confirmPassword,
    required bool agreedToTerms,
  });

  Future<Result<AuthSessionEntity>> guestSession();

  Future<Result<void>> logout({String? deviceToken});

  Future<Result<void>> registerDeviceToken({
    required String token,
    required String platform,
    String? deviceId,
  });

  Future<Result<void>> unregisterDeviceToken({required String token});

  Future<Result<void>> forgotPassword({required String email});

  Future<Result<OtpVerificationResultEntity>> verifyOtp({
    required String email,
    required String code,
    required String purpose,
  });

  Future<Result<void>> resendOtp({required String email, required String purpose});

  Future<Result<void>> resetPassword({
    required String resetToken,
    required String newPassword,
  });

  Future<Result<UserEntity>> getCurrentUser();
}
