import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/navigation/app_navigator.dart';
import 'package:elite_academy/core/utils/app_orientation.dart';
import 'package:elite_academy/core/navigation/app_routes.dart';
import 'package:elite_academy/core/navigation/app_startup_navigator.dart';
import 'package:elite_academy/core/security/screen_protection_scope.dart';
import 'package:elite_academy/core/theme/theme_app.dart';
import 'package:elite_academy/core/theme/theme_cubit.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/features/splash/presentation/views/splash_view.dart';

class EliteAcademyApp extends StatefulWidget {
  const EliteAcademyApp({super.key});

  @override
  State<EliteAcademyApp> createState() => _EliteAcademyAppState();
}

class _EliteAcademyAppState extends State<EliteAcademyApp> {
  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();
  bool? _tabletOrientations;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, themeState) {
        return MaterialApp(
          title: 'Elite Academy',
          debugShowCheckedModeBanner: false,
          scaffoldMessengerKey: _scaffoldMessengerKey,
          theme: ThemeApp.lightTheme,
          darkTheme: ThemeApp.darkTheme,
          themeMode: themeState.themeMode,
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          navigatorKey: AppNavigator.key,
          onGenerateRoute: AppRoutes.onGenerateRoute,
          builder: (context, child) {
            AppSizes.init(context);
            final tablet = AppOrientation.isTabletSize(MediaQuery.sizeOf(context));
            if (_tabletOrientations != tablet) {
              _tabletOrientations = tablet;
              unawaited(AppOrientation.applyForSize(MediaQuery.sizeOf(context)));
            }
            return ScreenProtectionScope(
              scaffoldMessengerKey: _scaffoldMessengerKey,
              child: SizedBox.expand(child: child),
            );
          },
          // Splash is the first Flutter UI — security runs after first frame.
          home: Builder(
            builder: (context) {
              return SplashView(
                onFinished: () => AppStartupNavigator.openInitial(context),
              );
            },
          ),
        );
      },
    );
  }
}
