import 'package:dio/dio.dart';
import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/core/network/api_constants.dart';
import 'package:elite_academy/features/authentication/data/models/user_model.dart';
import 'package:elite_academy/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:elite_academy/features/profile/domain/entities/referral_entity.dart';

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  ProfileRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<UserModel> getProfile() async {
    final response = await _client.get(ApiConstants.studentProfile);
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    return UserModel.fromJson(data);
  }

  @override
  Future<UserModel> updateProfile({
    String? fullName,
    String? phoneCountryCode,
    String? phoneNumber,
    String? university,
    String? major,
  }) async {
    final response = await _client.patch(
      ApiConstants.studentProfile,
      data: {
        if (fullName != null) 'fullName': fullName,
        if (phoneCountryCode != null) 'phoneCountryCode': phoneCountryCode,
        if (phoneNumber != null) 'phoneNumber': phoneNumber,
        if (university != null) 'university': university,
        if (major != null) 'major': major,
      },
    );
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    return UserModel.fromJson(data);
  }

  @override
  Future<UserModel> uploadAvatar({required FormData formData}) async {
    final response = await _client.postMultipart(
      ApiConstants.studentProfileAvatar,
      formData: formData,
    );
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    return UserModel.fromJson(data);
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _client.patch(
      ApiConstants.studentProfilePassword,
      data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
    );
  }

  @override
  Future<void> deleteAccount({required String password}) async {
    await _client.delete(
      ApiConstants.studentProfile,
      data: {'password': password},
    );
  }

  @override
  Future<void> updateNotificationPrefs({
    bool? notifyOrderUpdates,
    bool? notifyPromotions,
  }) async {
    await _client.patch(
      ApiConstants.studentProfileNotificationPrefs,
      data: {
        if (notifyOrderUpdates != null)
          'notifyOrderUpdates': notifyOrderUpdates,
        if (notifyPromotions != null) 'notifyPromotions': notifyPromotions,
      },
    );
  }

  @override
  Future<ReferralEntity> getReferral() async {
    final response = await _client.get(ApiConstants.studentProfileReferral);
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    return ReferralEntity(
      referralCode: (data['referralCode'] ?? '').toString(),
      successfulInvites: (data['successfulInvites'] as num?)?.toInt() ?? 0,
    );
  }
}
