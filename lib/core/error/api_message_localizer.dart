/// Maps backend / Joi / Nest error strings to app localization keys.
String? toErrorLocKey(String? raw) {
  final value = raw?.trim() ?? '';
  if (value.isEmpty) return null;

  if (value.startsWith('error_') ||
      value.startsWith('validation_') ||
      value.startsWith('change_password_')) {
    return value;
  }

  final lower = value.toLowerCase();
  final code = lower
      .replaceAll('-', '_')
      .replaceAll(' ', '_');

  switch (code) {
    case 'invalid_credentials':
    case 'invalid_email_or_password':
    case 'unauthorized':
      return 'error_unauthorized';
    case 'email_exists':
    case 'email_already_exists':
    case 'user_exists':
    case 'user_already_exists':
      return 'error_email_exists';
    case 'forbidden':
    case 'access_denied':
      return 'error_forbidden';
    case 'not_found':
    case 'user_not_found':
      return 'error_not_found';
    case 'conflict':
      return 'error_conflict';
    case 'otp_invalid':
    case 'invalid_otp':
    case 'invalid_or_expired_otp':
      return 'error_otp_invalid';
    case 'otp_expired':
    case 'token_expired':
    case 'reset_token_expired':
      return 'error_token_expired';
    case 'email_not_verified':
    case 'unverified_email':
      return 'error_email_unverified';
    case 'too_many_requests':
    case 'rate_limited':
      return 'error_rate_limit';
    case 'network_error':
      return 'error_network';
    case 'certificate_has_expired':
    case 'certificate_verify_failed':
      return 'error_ssl_expired';
    case 'timeout':
      return 'error_timeout';
  }

  if (lower.contains('invalid email or password') ||
      lower.contains('incorrect email or password') ||
      lower.contains('invalid credentials') ||
      (lower.contains('wrong') && lower.contains('password') && lower.contains('email'))) {
    return 'error_unauthorized';
  }
  if (lower.contains('email already') ||
      lower.contains('already registered') ||
      lower.contains('already exists') ||
      lower.contains('already in use') ||
      lower.contains('مستخدم بالفعل') ||
      lower.contains('البريد مستخدم')) {
    return 'error_email_exists';
  }
  if (lower.contains('current password') ||
      lower.contains('كلمة المرور الحالية')) {
    return 'change_password_incorrect_current';
  }
  if ((lower.contains('incorrect') || lower.contains('wrong')) &&
      lower.contains('password')) {
    return 'change_password_incorrect_current';
  }
  if (lower.contains('otp') &&
      (lower.contains('invalid') ||
          lower.contains('expired') ||
          lower.contains('incorrect') ||
          lower.contains('wrong'))) {
    return 'error_otp_invalid';
  }
  if (lower.contains('token') && lower.contains('expired')) {
    return 'error_token_expired';
  }
  if (lower.contains('verify') && lower.contains('email')) {
    return 'error_email_unverified';
  }
  if (lower.contains('too many') || lower.contains('rate limit')) {
    return 'error_rate_limit';
  }
  if (lower.contains('network') || lower.contains('socketexception')) {
    return 'error_network';
  }
  if (lower.contains('timeout') || lower.contains('timed out')) {
    return 'error_timeout';
  }
  if (lower.contains('enrolled') &&
      (lower.contains('instructor') || lower.contains('message'))) {
    return 'chat_instructor_enroll_required';
  }
  if (lower.contains('forbidden') || lower.contains('permission')) {
    return 'error_forbidden';
  }
  if (lower.contains('not found')) {
    return 'error_not_found';
  }
  if (lower.contains('must be a valid email') ||
      lower.contains('invalid email')) {
    return 'validation_email';
  }
  if (RegExp(r'"[^"]+"\s+is required', caseSensitive: false).hasMatch(value) ||
      lower.contains('is required')) {
    return 'validation_required';
  }
  if (lower.contains('must be at least') && lower.contains('character')) {
    return 'validation_password_length';
  }
  if (lower.contains('passwords') &&
      (lower.contains('match') || lower.contains('same'))) {
    return 'validation_password_mismatch';
  }
  if (lower.contains('phone')) {
    return 'validation_phone';
  }

  return null;
}
