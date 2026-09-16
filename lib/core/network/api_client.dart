import 'dart:async';

import 'package:dio/dio.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/network/api_constants.dart';
import 'package:elite_academy/core/network/api_error_parser.dart';
import 'package:elite_academy/core/network/token_storage.dart';

class ApiException implements Exception {
  ApiException(this.failure);
  final Failure failure;

  @override
  String toString() => failure.message;
}

/// Central Dio client with bearer auth injection.
class ApiClient {
  ApiClient({
    required TokenStorage tokenStorage,
    Dio? dio,
    Future<void> Function()? onUnauthorized,
  })  : _tokenStorage = tokenStorage,
        _onUnauthorized = onUnauthorized,
        _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: ApiConstants.baseUrl,
                connectTimeout: const Duration(seconds: 30),
                receiveTimeout: const Duration(seconds: 30),
                sendTimeout: const Duration(seconds: 30),
                headers: const {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
              ),
            ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = _tokenStorage.token;
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) {
          _maybeHandleUnauthorized(error);
          handler.next(error);
        },
      ),
    );
  }

  final Dio _dio;
  final TokenStorage _tokenStorage;
  Future<void> Function()? _onUnauthorized;

  void setUnauthorizedHandler(Future<void> Function()? handler) {
    _onUnauthorized = handler;
  }

  void _maybeHandleUnauthorized(DioException error) {
    if (error.response?.statusCode != 401) return;
    if (_onUnauthorized == null) return;
    if (!_tokenStorage.hasToken) return;
    final path = error.requestOptions.path;
    if (_isCredentialOrPublicAuth(path)) return;
    unawaited(_onUnauthorized!.call());
  }

  /// Login/OTP 401 is invalid credentials — do not wipe an existing session.
  static bool _isCredentialOrPublicAuth(String path) {
    const skip = [
      ApiConstants.authLogin,
      ApiConstants.authRegister,
      ApiConstants.authGuest,
      ApiConstants.authForgotPassword,
      ApiConstants.authVerifyOtp,
      ApiConstants.authResendOtp,
      ApiConstants.authResetPassword,
      ApiConstants.authLogout,
    ];
    return skip.any(path.contains);
  }

  Dio get dio => _dio;

  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _request(
      () => _dio.get(
        path,
        queryParameters: queryParameters,
        options: options,
      ),
    );
  }

  Future<Response<dynamic>> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _request(
      () => _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      ),
    );
  }

  Future<Response<dynamic>> patch(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _request(
      () => _dio.patch(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      ),
    );
  }

  Future<Response<dynamic>> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _request(
      () => _dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      ),
    );
  }

  Future<Response<dynamic>> postMultipart(
    String path, {
    required FormData formData,
    Options? options,
    void Function(int sent, int total)? onSendProgress,
  }) {
    return _request(
      () => _dio.post(
        path,
        data: formData,
        options: options,
        onSendProgress: onSendProgress,
      ),
    );
  }

  Future<Response<dynamic>> _request(
    Future<Response<dynamic>> Function() call,
  ) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw ApiException(ApiErrorParser.fromDio(e));
    } catch (e) {
      throw ApiException(UnknownFailure(message: e.toString()));
    }
  }

  /// Helper: unwrap `{ success, message, data }` envelopes.
  static Map<String, dynamic>? dataAsMap(Response<dynamic> response) {
    final body = response.data;
    if (body is! Map) return null;
    final data = body['data'];
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return null;
  }

  static List<dynamic> dataAsList(Response<dynamic> response) {
    final body = response.data;
    if (body is List) return body;
    if (body is! Map) return const [];
    final data = body['data'];
    if (data is List) return data;
    // Some list endpoints historically returned `{ data: { items: [] } }`.
    if (data is Map) {
      final items = data['items'];
      if (items is List) return items;
    }
    return const [];
  }

  /// Extracts `data.items` from paginated `{ success, data: { items, pagination } }`.
  static List<dynamic> dataAsItems(Response<dynamic> response) {
    final data = dataAsMap(response);
    if (data == null) return dataAsList(response);
    final items = data['items'];
    if (items is List) return items;
    return const [];
  }

  static String? messageOf(Response<dynamic> response) {
    final body = response.data;
    if (body is Map && body['message'] is String) {
      return body['message'] as String;
    }
    return null;
  }

  /// Extracts JWT from common backend shapes.
  static String? extractToken(Map<String, dynamic>? data) {
    if (data == null) return null;
    for (final key in ['token', 'accessToken', 'access_token']) {
      final value = data[key];
      if (value is String && value.isNotEmpty) return value;
    }
    final nested = data['tokens'];
    if (nested is Map) {
      final map = Map<String, dynamic>.from(nested);
      for (final key in ['token', 'accessToken', 'access_token']) {
        final value = map[key];
        if (value is String && value.isNotEmpty) return value;
      }
    }
    return null;
  }
}
