import 'package:elite_academy/features/authentication/domain/entities/user_entity.dart';

class AuthSessionEntity {
  const AuthSessionEntity({
    required this.token,
    this.user,
    this.isGuest = false,
    this.resetToken,
  });

  final String token;
  final UserEntity? user;
  final bool isGuest;
  final String? resetToken;
}

class OtpVerificationResultEntity {
  const OtpVerificationResultEntity({
    this.token,
    this.resetToken,
    this.user,
  });

  final String? token;
  final String? resetToken;
  final UserEntity? user;
}
