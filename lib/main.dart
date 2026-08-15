import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:elite_academy/app/elite_academy_app.dart';
import 'package:elite_academy/core/services/locale_service.dart';
import 'package:elite_academy/core/theme/theme_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  final themeViewModel = ThemeViewModel();
  await themeViewModel.load();

  final savedLocale = await LocaleService.loadSavedLocale();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('ar'),
        Locale('en'),
      ],
      path: 'assets/translations',
      fallbackLocale: const Locale('ar'),
      startLocale: savedLocale ?? const Locale('ar'),
      child: ChangeNotifierProvider<ThemeViewModel>.value(
        value: themeViewModel,
        child: const EliteAcademyApp(),
      ),
    ),
  );
}
