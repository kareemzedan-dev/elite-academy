import 'package:dio/dio.dart';
import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/authentication/domain/entities/user_entity.dart';
import 'package:elite_academy/features/profile/domain/entities/referral_entity.dart';

abstract class ProfileRepository {
  Future<Result<UserEntity>> getProfile();

  Future<Result<UserEntity>> updateProfile({
    String? fullName,
    String? phoneCountryCode,
    String? phoneNumber,
    String? university,
    String? major,
  });

  Future<Result<UserEntity>> uploadAvatar({required FormData formData});

  Future<Result<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<Result<void>> deleteAccount({required String password});

  Future<Result<void>> updateNotificationPrefs({
    bool? notifyOrderUpdates,
    bool? notifyPromotions,
  });

  Future<Result<ReferralEntity>> getReferral();
}
