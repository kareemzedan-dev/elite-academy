import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:elite_academy/core/error/api_message_localizer.dart';
import 'package:elite_academy/core/error/failures.dart';

/// Parses structured backend errors into [Failure]s.
class ApiErrorParser {
  ApiErrorParser._();

  static Failure fromDio(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const TimeoutFailure();
      case DioExceptionType.connectionError:
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
      case DioExceptionType.transformTimeout:
        return _fromTransport(error);
      case DioExceptionType.badResponse:
        return fromResponse(
          statusCode: error.response?.statusCode,
          data: error.response?.data,
        );
      case DioExceptionType.cancel:
        return const UnknownFailure(message: 'error_unknown');
    }
  }

  static Failure _fromTransport(DioException error) {
    debugPrint(
      '[Api] ${error.type} ${error.requestOptions.method} '
      '${error.requestOptions.uri} status=${error.response?.statusCode} '
      'err=${error.error} msg=${error.message}',
    );
    final text = '${error.error ?? ''} ${error.message ?? ''}'.toLowerCase();
    final sslExpired = text.contains('certificate has expired') ||
        text.contains('certificate_verify_failed') ||
        error.type == DioExceptionType.badCertificate;
    if (sslExpired) {
      return const ServerFailure(message: 'error_ssl_expired');
    }
    final offline = text.contains('failed host lookup') ||
        text.contains('network is unreachable') ||
        text.contains('no address associated') ||
        text.contains('nodename nor servname') ||
        text.contains('software caused connection abort');
    if (offline) {
      return const NetworkFailure();
    }
    return ServerFailure(
      message: 'error_server',
      statusCode: error.response?.statusCode,
    );
  }

  static Failure fromResponse({
    required int? statusCode,
    required dynamic data,
  }) {
    final map = _asMap(data);
    final code = _firstNonEmpty([
      map?['code']?.toString(),
      map?['errorCode']?.toString(),
      map?['error_code']?.toString(),
    ]);
    final errors = _parseFieldErrors(map?['errors'] ?? map?['fieldErrors']);
    final extracted = _extractMessage(data, map);
    final resolved = _toStoredMessage(
      raw: extracted,
      code: code,
      fallback: null,
    );

    if (errors.isNotEmpty) {
      final localizedFields = <String, String>{};
      for (final entry in errors.entries) {
        localizedFields[entry.key] =
            toErrorLocKey(entry.value) ?? entry.value;
      }
      return ValidationFailure(
        message: resolved ?? 'error_validation',
        fieldErrors: localizedFields,
        statusCode: statusCode ?? 400,
      );
    }

    switch (statusCode) {
      case 400:
        return ValidationFailure(
          message: resolved ?? 'error_validation',
          fieldErrors: const {},
          statusCode: 400,
        );
      case 401:
        return UnauthorizedFailure(
          message: resolved ?? 'error_unauthorized',
        );
      case 403:
        return ForbiddenFailure(
          message: resolved ?? 'error_forbidden',
        );
      case 404:
        return NotFoundFailure(
          message: resolved ?? 'error_not_found',
        );
      case 409:
        return ConflictFailure(
          message: resolved ?? 'error_conflict',
          statusCode: 409,
        );
      case 429:
        return UnknownFailure(
          message: resolved ?? 'error_rate_limit',
          statusCode: 429,
        );
      default:
        if (statusCode != null && statusCode >= 500) {
          return ServerFailure(
            message: resolved ?? 'error_server',
            statusCode: statusCode,
          );
        }
        return UnknownFailure(
          message: resolved ?? 'error_unknown',
          statusCode: statusCode,
        );
    }
  }

  static String? _toStoredMessage({
    required String? raw,
    required String? code,
    required String? fallback,
  }) {
    return toErrorLocKey(code) ??
        toErrorLocKey(raw) ??
        (raw != null && raw.trim().isNotEmpty ? raw.trim() : fallback);
  }

  static String? _extractMessage(dynamic data, Map<String, dynamic>? map) {
    if (data is String && data.trim().isNotEmpty) return data.trim();
    if (map == null) return null;

    final nested = _asMap(map['data']) ?? _asMap(map['error']);
    final candidates = <dynamic>[
      map['message'],
      map['errorMessage'],
      map['msg'],
      map['error'],
      nested?['message'],
      nested?['errorMessage'],
    ];
    for (final candidate in candidates) {
      final text = _stringifyMessage(candidate);
      if (text != null) return text;
    }
    return null;
  }

  static String? _stringifyMessage(dynamic value) {
    if (value == null) return null;
    if (value is String) {
      final trimmed = value.trim();
      return trimmed.isEmpty || trimmed.toLowerCase() == 'null'
          ? null
          : trimmed;
    }
    if (value is List) {
      final parts = value
          .map(_stringifyMessage)
          .whereType<String>()
          .where((s) => s.isNotEmpty)
          .toList();
      if (parts.isEmpty) return null;
      return parts.join('\n');
    }
    if (value is Map) {
      return _stringifyMessage(value['message'] ?? value['msg']);
    }
    return null;
  }

  static Map<String, dynamic>? _asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return null;
  }

  static String? _firstNonEmpty(List<String?> values) {
    for (final value in values) {
      final trimmed = value?.trim();
      if (trimmed != null && trimmed.isNotEmpty) return trimmed;
    }
    return null;
  }

  /// Converts `body.email` / `query.section` → `email` / `section`.
  static Map<String, String> _parseFieldErrors(dynamic raw) {
    if (raw == null) return const {};
    final out = <String, String>{};
    if (raw is List) {
      for (final item in raw) {
        if (item is! Map) continue;
        final fieldRaw = item['field']?.toString() ?? item['path']?.toString();
        final message = _stringifyMessage(
          item['message'] ?? item['msg'] ?? item['error'],
        );
        if (fieldRaw == null || message == null) continue;
        out[_normalizeField(fieldRaw)] = message;
      }
      return out;
    }
    if (raw is Map) {
      for (final entry in raw.entries) {
        final message = _stringifyMessage(entry.value);
        if (message == null) continue;
        out[_normalizeField(entry.key.toString())] = message;
      }
    }
    return out;
  }

  static String _normalizeField(String field) {
    final parts = field.split('.');
    if (parts.length >= 2 &&
        (parts.first == 'body' ||
            parts.first == 'query' ||
            parts.first == 'params')) {
      return parts.sublist(1).join('.');
    }
    return field;
  }
}
