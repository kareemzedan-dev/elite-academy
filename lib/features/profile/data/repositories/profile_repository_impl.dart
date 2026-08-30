import 'package:dio/dio.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/features/authentication/domain/entities/user_entity.dart';
import 'package:elite_academy/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:elite_academy/features/profile/domain/entities/referral_entity.dart';
import 'package:elite_academy/features/profile/domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl({required ProfileRemoteDataSource remote})
      : _remote = remote;

  final ProfileRemoteDataSource _remote;

  @override
  Future<Result<UserEntity>> getProfile() async {
    try {
      return Success(await _remote.getProfile());
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<UserEntity>> updateProfile({
    String? fullName,
    String? phoneCountryCode,
    String? phoneNumber,
    String? university,
    String? major,
  }) async {
    try {
      return Success(
        await _remote.updateProfile(
          fullName: fullName,
          phoneCountryCode: phoneCountryCode,
          phoneNumber: phoneNumber,
          university: university,
          major: major,
        ),
      );
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<UserEntity>> uploadAvatar({required FormData formData}) async {
    try {
      return Success(await _remote.uploadAvatar(formData: formData));
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _remote.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      return const Success(null);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<void>> deleteAccount({required String password}) async {
    try {
      await _remote.deleteAccount(password: password);
      return const Success(null);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<void>> updateNotificationPrefs({
    bool? notifyOrderUpdates,
    bool? notifyPromotions,
  }) async {
    try {
      await _remote.updateNotificationPrefs(
        notifyOrderUpdates: notifyOrderUpdates,
        notifyPromotions: notifyPromotions,
      );
      return const Success(null);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<ReferralEntity>> getReferral() async {
    try {
      return Success(await _remote.getReferral());
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }
}
