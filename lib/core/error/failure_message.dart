import 'package:easy_localization/easy_localization.dart';
import 'package:elite_academy/core/error/api_message_localizer.dart';
import 'package:elite_academy/core/error/failures.dart';

/// Maps [Failure] to a localized user-facing string.
String failureMessage(Failure failure) {
  if (failure is ValidationFailure && failure.fieldErrors.isNotEmpty) {
    final parts = failure.fieldErrors.values
        .map(localizeErrorText)
        .where((text) => text.trim().isNotEmpty)
        .toSet()
        .toList();
    if (parts.isNotEmpty) return parts.join('\n');
  }
  return localizeErrorText(failure.message);
}

/// Parses a backend or local error string into the current locale.
String localizeErrorText(String? raw) {
  final value = raw?.trim() ?? '';
  if (value.isEmpty) return 'error_unknown'.tr();

  final mapped = toErrorLocKey(value);
  if (mapped != null) return mapped.tr();

  final translated = value.tr();
  if (translated != value) return translated;

  return value;
}
