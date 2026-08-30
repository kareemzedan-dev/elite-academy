import 'package:flutter_test/flutter_test.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:elite_academy/app/elite_academy_app.dart';
import 'package:elite_academy/core/di/app_dependencies.dart';
import 'package:elite_academy/core/theme/theme_cubit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('Select language screen renders', (tester) async {
    final dependencies = await AppDependencies.create();
    final themeCubit = ThemeCubit();

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('ar'), Locale('en')],
        path: 'assets/translations',
        fallbackLocale: const Locale('ar'),
        startLocale: const Locale('ar'),
        child: MultiRepositoryProvider(
          providers: dependencies.repositoryProviders(),
          child: BlocProvider<ThemeCubit>.value(
            value: themeCubit,
            child: const EliteAcademyApp(),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.textContaining('لغتك'), findsOneWidget);
    expect(find.text('متابعة'), findsOneWidget);
  });
}
