import 'package:dio/dio.dart';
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
        return const NetworkFailure();
      case DioExceptionType.badResponse:
        return fromResponse(
          statusCode: error.response?.statusCode,
          data: error.response?.data,
        );
      case DioExceptionType.cancel:
        return const UnknownFailure(message: 'error_unknown');
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
      case DioExceptionType.transformTimeout:
        return const NetworkFailure();
    }
  }

  static Failure fromResponse({
    required int? statusCode,
    required dynamic data,
  }) {
    final map = _asMap(data);
    final message = (map?['message'] as String?)?.trim();
    final errors = _parseFieldErrors(map?['errors']);

    if (errors.isNotEmpty) {
      return ValidationFailure(
        message: (message == null || message.isEmpty)
            ? 'error_validation'
            : message,
        fieldErrors: errors,
        statusCode: statusCode ?? 400,
      );
    }

    final resolvedMessage =
        (message == null || message.isEmpty) ? null : message;

    switch (statusCode) {
      case 400:
        return ValidationFailure(
          message: resolvedMessage ?? 'error_validation',
          fieldErrors: const {},
          statusCode: 400,
        );
      case 401:
        return UnauthorizedFailure(
          message: resolvedMessage ?? 'error_unauthorized',
        );
      case 403:
        return ForbiddenFailure(
          message: resolvedMessage ?? 'error_forbidden',
        );
      case 404:
        return NotFoundFailure(
          message: resolvedMessage ?? 'error_not_found',
        );
      case 409:
        return ConflictFailure(
          message: resolvedMessage ?? 'error_conflict',
          statusCode: 409,
        );
      default:
        if (statusCode != null && statusCode >= 500) {
          return ServerFailure(
            message: resolvedMessage ?? 'error_server',
            statusCode: statusCode,
          );
        }
        return UnknownFailure(
          message: resolvedMessage ?? 'error_unknown',
          statusCode: statusCode,
        );
    }
  }

  static Map<String, dynamic>? _asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return null;
  }

  /// Converts `body.email` / `query.section` → `email` / `section`.
  static Map<String, String> _parseFieldErrors(dynamic raw) {
    if (raw is! List) return const {};
    final out = <String, String>{};
    for (final item in raw) {
      if (item is! Map) continue;
      final fieldRaw = item['field']?.toString();
      final message = item['message']?.toString();
      if (fieldRaw == null || message == null) continue;
      out[_normalizeField(fieldRaw)] = message;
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
