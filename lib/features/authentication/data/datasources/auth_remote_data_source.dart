import 'package:elite_academy/features/authentication/data/models/user_model.dart';
import 'package:elite_academy/features/authentication/domain/entities/auth_session_entity.dart';

abstract class AuthRemoteDataSource {
  Future<AuthSessionEntity> login({
    required String email,
    required String password,
  });

  Future<void> register({
    required String fullName,
    required String email,
    String? phoneCountryCode,
    String? phoneNumber,
    required String password,
    required String confirmPassword,
    required bool agreedToTerms,
  });

  Future<AuthSessionEntity> guestSession();

  Future<void> logout({String? deviceToken});

  Future<void> registerDeviceToken({
    required String token,
    required String platform,
    String? deviceId,
  });

  Future<void> unregisterDeviceToken({required String token});

  Future<void> forgotPassword({required String email});

  Future<OtpVerificationResultEntity> verifyOtp({
    required String email,
    required String code,
    required String purpose,
  });

  Future<void> resendOtp({required String email, required String purpose});

  Future<void> resetPassword({
    required String resetToken,
    required String newPassword,
  });

  Future<UserModel> getCurrentUser();
}
