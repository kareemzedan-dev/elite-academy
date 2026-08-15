import 'package:flutter_test/flutter_test.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:elite_academy/app/elite_academy_app.dart';
import 'package:elite_academy/core/theme/theme_view_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('Select language screen renders', (tester) async {
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('ar'), Locale('en')],
        path: 'assets/translations',
        fallbackLocale: const Locale('ar'),
        startLocale: const Locale('ar'),
        child: ChangeNotifierProvider(
          create: (_) => ThemeViewModel(),
          child: const EliteAcademyApp(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.textContaining('لغتك'), findsOneWidget);
    expect(find.text('متابعة'), findsOneWidget);
  });
}
