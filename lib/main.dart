import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/app/elite_academy_app.dart';
import 'package:elite_academy/core/di/app_dependencies.dart';
import 'package:elite_academy/core/services/locale_service.dart';
import 'package:elite_academy/core/theme/theme_cubit.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/session_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  final themeCubit = ThemeCubit();
  await themeCubit.load();

  final dependencies = await AppDependencies.create();
  final savedLocale = await LocaleService.loadSavedLocale();

  // Restore session before first frame when possible (Splash is still first UI).
  await dependencies.sessionCubit.restore();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Splash must paint immediately — device/screen security runs after first
  // frame inside SplashView (see AppStartupSecurity).
  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('ar'),
        Locale('en'),
      ],
      path: 'assets/translations',
      fallbackLocale: const Locale('ar'),
      startLocale: savedLocale ?? const Locale('ar'),
      child: MultiRepositoryProvider(
        providers: dependencies.repositoryProviders(),
        child: MultiBlocProvider(
          providers: [
            BlocProvider<ThemeCubit>.value(value: themeCubit),
            BlocProvider<SessionCubit>.value(value: dependencies.sessionCubit),
          ],
          child: const EliteAcademyApp(),
        ),
      ),
    ),
  );
}
