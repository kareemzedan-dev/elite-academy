import 'package:easy_localization/easy_localization.dart';
import 'package:elite_academy/core/error/failures.dart';

/// Maps [Failure] to a localized user-facing string.
String failureMessage(Failure failure) {
  final raw = failure.message.trim();
  // Backend may return a localization key or a plain message.
  if (raw.startsWith('error_') || raw.startsWith('validation_')) {
    return raw.tr();
  }
  if (raw.isNotEmpty) return raw;
  return 'error_unknown'.tr();
}
