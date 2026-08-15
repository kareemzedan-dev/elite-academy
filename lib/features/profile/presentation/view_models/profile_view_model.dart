import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/services/locale_service.dart';
import 'package:elite_academy/features/language/domain/entities/app_language.dart';
import 'package:elite_academy/features/profile/domain/entities/profile_user.dart';
import 'package:elite_academy/features/profile/domain/profile_demo_data.dart';

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({AppLanguage? initialLanguage})
      : _language = initialLanguage ?? AppLanguage.arabic;

  final ProfileUser user = ProfileDemoData.user;

  AppLanguage _language;
  bool _orderNotifications = true;
  bool _offersNotifications = false;

  AppLanguage get language => _language;
  bool get orderNotifications => _orderNotifications;
  bool get offersNotifications => _offersNotifications;
  bool get isArabic => _language == AppLanguage.arabic;

  void toggleOrderNotifications(bool value) {
    if (_orderNotifications == value) return;
    _orderNotifications = value;
    notifyListeners();
  }

  void toggleOffersNotifications(bool value) {
    if (_offersNotifications == value) return;
    _offersNotifications = value;
    notifyListeners();
  }

  Future<void> setLanguage(BuildContext context, AppLanguage language) async {
    if (_language == language) return;
    _language = language;
    notifyListeners();
    final locale = Locale(language.code);
    await context.setLocale(locale);
    await LocaleService.saveLocale(locale);
  }
}
