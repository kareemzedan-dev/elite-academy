/// Domain-level failures shared across features.
sealed class Failure {
  const Failure({
    required this.message,
    this.statusCode,
  });

  final String message;
  final int? statusCode;
}

final class NetworkFailure extends Failure {
  const NetworkFailure({super.message = 'error_network', super.statusCode});
}

final class TimeoutFailure extends Failure {
  const TimeoutFailure({super.message = 'error_timeout', super.statusCode});
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({
    super.message = 'error_unauthorized',
    super.statusCode = 401,
  });
}

final class ForbiddenFailure extends Failure {
  const ForbiddenFailure({
    super.message = 'error_forbidden',
    super.statusCode = 403,
  });
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure({
    super.message = 'error_not_found',
    super.statusCode = 404,
  });
}

final class ConflictFailure extends Failure {
  const ConflictFailure({
    required super.message,
    super.statusCode = 409,
  });
}

final class ServerFailure extends Failure {
  const ServerFailure({
    super.message = 'error_server',
    super.statusCode,
  });
}

final class UnknownFailure extends Failure {
  const UnknownFailure({
    super.message = 'error_unknown',
    super.statusCode,
  });
}

/// Validation / field-level API errors.
final class ValidationFailure extends Failure {
  const ValidationFailure({
    required super.message,
    required this.fieldErrors,
    super.statusCode = 400,
  });

  /// Normalized field name → message (e.g. `email` → `"email" is required`).
  final Map<String, String> fieldErrors;

  String? errorFor(String field) => fieldErrors[field];
}
