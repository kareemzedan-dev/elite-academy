import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/services/locale_service.dart';
import 'package:elite_academy/features/language/domain/entities/app_language.dart';

class SelectLanguageViewModel extends ChangeNotifier {
  SelectLanguageViewModel({AppLanguage? initialLanguage})
      : _selectedLanguage = initialLanguage ?? AppLanguage.arabic;

  AppLanguage _selectedLanguage;
  bool _isSubmitting = false;

  AppLanguage get selectedLanguage => _selectedLanguage;

  bool get isSubmitting => _isSubmitting;

  bool isSelected(AppLanguage language) => _selectedLanguage == language;

  void selectLanguage(AppLanguage language) {
    if (_selectedLanguage == language) return;
    _selectedLanguage = language;
    notifyListeners();
  }

  Future<void> continuePressed(BuildContext context) async {
    if (_isSubmitting) return;
    _isSubmitting = true;
    notifyListeners();

    try {
      final locale = Locale(_selectedLanguage.code);
      await context.setLocale(locale);
      await LocaleService.saveLocale(locale);
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
