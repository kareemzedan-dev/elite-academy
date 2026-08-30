import 'package:dio/dio.dart';
import 'package:elite_academy/features/authentication/data/models/user_model.dart';
import 'package:elite_academy/features/profile/domain/entities/referral_entity.dart';

abstract class ProfileRemoteDataSource {
  Future<UserModel> getProfile();

  Future<UserModel> updateProfile({
    String? fullName,
    String? phoneCountryCode,
    String? phoneNumber,
    String? university,
    String? major,
  });

  Future<UserModel> uploadAvatar({required FormData formData});

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<void> deleteAccount({required String password});

  Future<void> updateNotificationPrefs({
    bool? notifyOrderUpdates,
    bool? notifyPromotions,
  });

  Future<ReferralEntity> getReferral();
}
