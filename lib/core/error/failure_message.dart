import 'package:easy_localization/easy_localization.dart';
import 'package:elite_academy/core/error/api_message_localizer.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';

/// Maps [Failure] to a localized user-facing string.
String failureMessage(Failure failure) {
  if (failure is ValidationFailure && failure.fieldErrors.isNotEmpty) {
    final parts = failure.fieldErrors.entries
        .map((entry) {
          final mapped = toErrorLocKey(entry.value) ?? entry.value;
          if (mapped == 'validation_required') {
            return 'service_form_missing_required'.tr(args: [entry.key]);
          }
          return localizeErrorText(entry.value);
        })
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

  final missingFields = RegExp(
    r'^Missing required fields:\s*(.*)$',
    caseSensitive: false,
  ).firstMatch(value);
  if (missingFields != null) {
    return 'service_form_missing_required'.tr(
      args: [missingFields.group(1)?.trim() ?? ''],
    );
  }

  final joiRequired = RegExp(
    r'^"?([^"]+)"?\s+is required\.?$',
    caseSensitive: false,
  ).firstMatch(value);
  if (joiRequired != null) {
    return 'service_form_missing_required'.tr(
      args: [joiRequired.group(1)?.trim() ?? ''],
    );
  }

  final mapped = toErrorLocKey(value);
  if (mapped != null) return mapped.tr();

  return value.trOrRaw();
}
