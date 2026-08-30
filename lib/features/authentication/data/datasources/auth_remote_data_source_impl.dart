import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/core/network/api_constants.dart';
import 'package:elite_academy/features/authentication/data/datasources/auth_remote_data_source.dart';
import 'package:elite_academy/features/authentication/data/models/user_model.dart';
import 'package:elite_academy/features/authentication/domain/entities/auth_session_entity.dart';

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<AuthSessionEntity> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.post(
      ApiConstants.authLogin,
      data: {
        'email': email,
        'password': password,
      },
    );
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    final token = ApiClient.extractToken(data) ?? '';
    final userJson = data['user'];
    return AuthSessionEntity(
      token: token,
      user: userJson is Map
          ? UserModel.fromJson(Map<String, dynamic>.from(userJson))
          : null,
    );
  }

  @override
  Future<void> register({
    required String fullName,
    required String email,
    required String phoneCountryCode,
    required String phoneNumber,
    required String password,
    required String confirmPassword,
    required bool agreedToTerms,
  }) async {
    await _client.post(
      ApiConstants.authRegister,
      data: {
        'fullName': fullName,
        'email': email,
        'phoneCountryCode': phoneCountryCode,
        'phoneNumber': phoneNumber,
        'password': password,
        'confirmPassword': confirmPassword,
        'agreedToTerms': agreedToTerms,
      },
    );
  }

  @override
  Future<AuthSessionEntity> guestSession() async {
    final response = await _client.post(ApiConstants.authGuest);
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    final token = ApiClient.extractToken(data) ?? '';
    return AuthSessionEntity(
      token: token,
      isGuest: data['isGuest'] == true || true,
    );
  }

  @override
  Future<void> logout() async {
    await _client.post(ApiConstants.authLogout);
  }

  @override
  Future<void> forgotPassword({required String email}) async {
    await _client.post(
      ApiConstants.authForgotPassword,
      data: {'email': email},
    );
  }

  @override
  Future<OtpVerificationResultEntity> verifyOtp({
    required String email,
    required String code,
  }) async {
    final response = await _client.post(
      ApiConstants.authVerifyOtp,
      data: {
        'email': email,
        'code': code,
      },
    );
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    final userJson = data['user'];
    return OtpVerificationResultEntity(
      token: ApiClient.extractToken(data),
      resetToken: data['resetToken']?.toString(),
      user: userJson is Map
          ? UserModel.fromJson(Map<String, dynamic>.from(userJson))
          : null,
    );
  }

  @override
  Future<void> resendOtp({required String email}) async {
    await _client.post(
      ApiConstants.authResendOtp,
      data: {'email': email},
    );
  }

  @override
  Future<void> resetPassword({
    required String resetToken,
    required String newPassword,
  }) async {
    await _client.post(
      ApiConstants.authResetPassword,
      data: {
        'resetToken': resetToken,
        'newPassword': newPassword,
      },
    );
  }

  @override
  Future<UserModel> getCurrentUser() async {
    final response = await _client.get(ApiConstants.authMe);
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    return UserModel.fromJson(data);
  }
}
