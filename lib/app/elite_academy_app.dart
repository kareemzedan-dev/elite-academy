import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:elite_academy/core/navigation/app_routes.dart';
import 'package:elite_academy/core/theme/theme_app.dart';
import 'package:elite_academy/core/theme/theme_view_model.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/features/authentication/presentation/views/login_view.dart';
import 'package:elite_academy/features/language/presentation/views/select_language_view.dart';
import 'package:elite_academy/features/onboarding/presentation/views/onboarding_view.dart';
import 'package:elite_academy/features/splash/presentation/views/splash_view.dart';

class EliteAcademyApp extends StatelessWidget {
  const EliteAcademyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeViewModel>(
      builder: (context, themeViewModel, _) {
        return MaterialApp(
          title: 'Elite Academy',
          debugShowCheckedModeBanner: false,
          theme: ThemeApp.lightTheme,
          darkTheme: ThemeApp.darkTheme,
          themeMode: themeViewModel.themeMode,
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          onGenerateRoute: AppRoutes.onGenerateRoute,
          builder: (context, child) {
            AppSizes.init(context);
            return SizedBox.expand(child: child);
          },
          home: Builder(
            builder: (context) {
              return SplashView(
                onFinished: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (languageContext) => SelectLanguageView(
                        onContinueSuccess: () {
                          Navigator.of(languageContext).push(
                            MaterialPageRoute<void>(
                              builder: (onboardingContext) => OnboardingView(
                                onFinished: () {
                                  Navigator.of(onboardingContext)
                                      .pushAndRemoveUntil(
                                    MaterialPageRoute<void>(
                                      builder: (_) => const LoginView(),
                                    ),
                                    (_) => false,
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
