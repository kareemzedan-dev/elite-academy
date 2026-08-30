import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleService {
  LocaleService._();

  static const String prefsKey = 'app_locale';

  /// True once the user has confirmed a language on the selection screen.
  static Future<bool> isLanguageSelected() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(prefsKey);
    return code != null && code.isNotEmpty;
  }

  static Future<Locale?> loadSavedLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(prefsKey);
    if (code == null || code.isEmpty) return null;
    return Locale(code);
  }

  static Future<void> saveLocale(Locale locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(prefsKey, locale.languageCode);
  }
}
