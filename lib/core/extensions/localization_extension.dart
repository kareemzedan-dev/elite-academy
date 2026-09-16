import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

extension LocalizationExtension on BuildContext {
  bool get isArabic => locale.languageCode == 'ar';

  bool get isEnglish => locale.languageCode == 'en';

  /// Displays a localization key when it exists; otherwise returns [value] as-is.
  ///
  /// Use for fields that may hold either a translation key or API/plain text
  /// (course titles, category names, FAQ content, etc.).
  String displayText(
    String value, {
    List<String>? args,
    Map<String, String>? namedArgs,
    String? gender,
  }) {
    return value.trOrRaw(args: args, namedArgs: namedArgs, gender: gender);
  }

  String itemsCountLabel(int count) =>
      displayText('course_home_items_count', args: ['$count']);

  String minutesLabel(int minutes) =>
      displayText('course_home_minutes', args: ['$minutes']);
}

extension LocalizedStringExtension on String {
  /// Translates only when the key exists in the loaded locale files.
  /// Otherwise returns the raw string (no missing-key warnings).
  String trOrRaw({
    List<String>? args,
    Map<String, String>? namedArgs,
    String? gender,
  }) {
    if (isEmpty) return this;
    // Top-level `trExists(key)`; String extension `this.tr(...)`.
    if (trExists(this)) {
      return this.tr(args: args, namedArgs: namedArgs, gender: gender);
    }
    return this;
  }
}
