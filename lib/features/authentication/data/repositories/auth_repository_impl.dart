import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/core/network/token_storage.dart';
import 'package:elite_academy/features/authentication/data/datasources/auth_remote_data_source.dart';
import 'package:elite_academy/features/authentication/domain/entities/auth_session_entity.dart';
import 'package:elite_academy/features/authentication/domain/entities/user_entity.dart';
import 'package:elite_academy/features/authentication/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required TokenStorage tokenStorage,
  })  : _remote = remote,
        _tokenStorage = tokenStorage;

  final AuthRemoteDataSource _remote;
  final TokenStorage _tokenStorage;

  @override
  Future<Result<AuthSessionEntity>> login({
    required String email,
    required String password,
  }) async {
    try {
      final session = await _remote.login(email: email, password: password);
      if (session.token.trim().isEmpty) {
        return const Err(UnauthorizedFailure());
      }
      await _tokenStorage.saveToken(session.token);
      await _tokenStorage.saveRole(session.user?.role);
      return Success(session);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<void>> register({
    required String fullName,
    required String email,
    String? phoneCountryCode,
    String? phoneNumber,
    required String password,
    required String confirmPassword,
    required bool agreedToTerms,
  }) async {
    try {
      await _remote.register(
        fullName: fullName,
        email: email,
        phoneCountryCode: phoneCountryCode,
        phoneNumber: phoneNumber,
        password: password,
        confirmPassword: confirmPassword,
        agreedToTerms: agreedToTerms,
      );
      return const Success(null);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<AuthSessionEntity>> guestSession() async {
    try {
      final session = await _remote.guestSession();
      if (session.token.trim().isEmpty) {
        return const Err(UnauthorizedFailure());
      }
      await _tokenStorage.saveToken(session.token, isGuest: true);
      return Success(session);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<void>> logout({String? deviceToken}) async {
    try {
      if (deviceToken != null && deviceToken.isNotEmpty) {
        try {
          await _remote.unregisterDeviceToken(token: deviceToken);
        } catch (_) {}
      }
      await _remote.logout(deviceToken: deviceToken);
      await _tokenStorage.clear();
      return const Success(null);
    } on ApiException catch (e) {
      await _tokenStorage.clear();
      return Err(e.failure);
    } catch (e) {
      await _tokenStorage.clear();
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<void>> registerDeviceToken({
    required String token,
    required String platform,
    String? deviceId,
  }) async {
    try {
      await _remote.registerDeviceToken(
        token: token,
        platform: platform,
        deviceId: deviceId,
      );
      return const Success(null);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<void>> unregisterDeviceToken({required String token}) async {
    try {
      await _remote.unregisterDeviceToken(token: token);
      return const Success(null);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<void>> forgotPassword({required String email}) async {
    try {
      await _remote.forgotPassword(email: email);
      return const Success(null);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<OtpVerificationResultEntity>> verifyOtp({
    required String email,
    required String code,
    required String purpose,
  }) async {
    try {
      final result = await _remote.verifyOtp(
        email: email,
        code: code,
        purpose: purpose,
      );
      final token = result.token;
      if (token != null && token.isNotEmpty) {
        await _tokenStorage.saveToken(token);
        await _tokenStorage.saveRole(result.user?.role);
      }
      return Success(result);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<void>> resendOtp({
    required String email,
    required String purpose,
  }) async {
    try {
      await _remote.resendOtp(email: email, purpose: purpose);
      return const Success(null);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<void>> resetPassword({
    required String resetToken,
    required String newPassword,
  }) async {
    try {
      await _remote.resetPassword(
        resetToken: resetToken,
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
  Future<Result<UserEntity>> getCurrentUser() async {
    try {
      final user = await _remote.getCurrentUser();
      await _tokenStorage.saveRole(user.role);
      return Success(user);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }
}
