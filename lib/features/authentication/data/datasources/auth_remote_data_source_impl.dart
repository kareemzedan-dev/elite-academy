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
      data: {'email': email, 'password': password},
    );
    final data = _authPayload(response);
    final token = ApiClient.extractToken(data) ?? '';
    return AuthSessionEntity(token: token, user: UserModel.tryParse(data));
  }

  @override
  Future<void> register({
    required String fullName,
    required String email,
    String? phoneCountryCode,
    String? phoneNumber,
    required String password,
    required String confirmPassword,
    required bool agreedToTerms,
  }) async {
    final phone = phoneNumber?.trim() ?? '';
    await _client.post(
      ApiConstants.authRegister,
      data: {
        'fullName': fullName,
        'email': email,
        if (phone.isNotEmpty) ...{
          'phoneCountryCode': phoneCountryCode,
          'phoneNumber': phone,
        },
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
    return AuthSessionEntity(token: token, isGuest: data['isGuest'] != false);
  }

  @override
  Future<void> logout({String? deviceToken}) async {
    await _client.post(
      ApiConstants.authLogout,
      data: {
        if (deviceToken != null && deviceToken.isNotEmpty)
          'deviceToken': deviceToken,
      },
    );
  }

  @override
  Future<void> registerDeviceToken({
    required String token,
    required String platform,
    String? deviceId,
  }) async {
    await _client.post(
      ApiConstants.authDeviceTokens,
      data: {
        'token': token,
        'platform': platform,
        if (deviceId != null && deviceId.isNotEmpty) 'deviceId': deviceId,
      },
    );
  }

  @override
  Future<void> unregisterDeviceToken({required String token}) async {
    await _client.delete(ApiConstants.authDeviceTokens, data: {'token': token});
  }

  @override
  Future<void> forgotPassword({required String email}) async {
    await _client.post(ApiConstants.authForgotPassword, data: {'email': email});
  }

  @override
  Future<OtpVerificationResultEntity> verifyOtp({
    required String email,
    required String code,
    required String purpose,
  }) async {
    final response = await _client.post(
      ApiConstants.authVerifyOtp,
      data: {'email': email, 'code': code, 'purpose': purpose},
    );
    final data = _authPayload(response);
    final body = response.data;
    final root = body is Map
        ? Map<String, dynamic>.from(body)
        : const <String, dynamic>{};
    final rawReset = (data['resetToken'] ?? root['resetToken'])?.toString().trim();
    return OtpVerificationResultEntity(
      token: ApiClient.extractToken(data) ?? ApiClient.extractToken(root),
      resetToken: (rawReset == null || rawReset.isEmpty || rawReset == 'null')
          ? null
          : rawReset,
      user: UserModel.tryParse(data) ?? UserModel.tryParse(root),
    );
  }

  @override
  Future<void> resendOtp({
    required String email,
    required String purpose,
  }) async {
    await _client.post(
      ApiConstants.authResendOtp,
      data: {'email': email, 'purpose': purpose},
    );
  }

  @override
  Future<void> resetPassword({
    required String resetToken,
    required String newPassword,
  }) async {
    await _client.post(
      ApiConstants.authResetPassword,
      data: {'resetToken': resetToken, 'newPassword': newPassword},
    );
  }

  @override
  Future<UserModel> getCurrentUser() async {
    final response = await _client.get(ApiConstants.authMe);
    final data = _authPayload(response);
    final nested = data['user'];
    if (nested is Map) {
      return UserModel.fromJson(Map<String, dynamic>.from(nested));
    }
    return UserModel.fromJson(data);
  }

  static Map<String, dynamic> _authPayload(dynamic response) {
    final nested = ApiClient.dataAsMap(response);
    if (nested != null) return nested;
    final body = response.data;
    if (body is Map) return Map<String, dynamic>.from(body);
    return const <String, dynamic>{};
  }
}
