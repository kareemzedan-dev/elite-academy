import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker_android/image_picker_android.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:elite_academy/app/app_guard.dart';
import 'package:elite_academy/app/elite_academy_app.dart';
import 'package:elite_academy/core/di/app_dependencies.dart';
import 'package:elite_academy/core/services/locale_service.dart';
import 'package:elite_academy/core/theme/theme_cubit.dart';
import 'package:elite_academy/core/utils/app_orientation.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/session_cubit.dart';
import 'package:elite_academy/features/notifications/data/services/push_notification_service.dart';
import 'package:elite_academy/features/notifications/presentation/cubits/unread_notifications_cubit.dart';
import 'package:elite_academy/firebase_options.dart';

void main() {
  runZonedGuarded(() {
    unawaited(_startApp());
  }, reportGuardedError);
}

Future<void> _startApp() async {
  WidgetsFlutterBinding.ensureInitialized();
  installAppGuards();

  if (kReleaseMode) {
    debugPrint = (String? message, {int? wrapWidth}) {};
  }

  try {
    await _runEliteAcademy();
  } catch (error, stack) {
    reportGuardedError(error, stack);
    runApp(BootstrapFallbackApp(onRetry: () => unawaited(_startApp())));
  }
}

Future<void> _runEliteAcademy() async {
  _configureAndroidPhotoPicker();
  await _configureFirebase();
  await EasyLocalization.ensureInitialized();

  final themeCubit = ThemeCubit();
  await themeCubit.load();

  final dependencies = await AppDependencies.create();
  final savedLocale = await LocaleService.loadSavedLocale();

  try {
    await dependencies.sessionCubit.restore();
  } catch (error, stack) {
    reportGuardedError(error, stack);
  }

  try {
    await AppOrientation.applyFromPlatformView();
  } catch (error, stack) {
    reportGuardedError(error, stack);
  }

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('ar'), Locale('en')],
      path: 'assets/translations',
      fallbackLocale: const Locale('ar'),
      startLocale: savedLocale ?? const Locale('ar'),
      child: MultiRepositoryProvider(
        providers: dependencies.repositoryProviders(),
        child: MultiBlocProvider(
          providers: [
            BlocProvider<ThemeCubit>.value(value: themeCubit),
            BlocProvider<SessionCubit>.value(value: dependencies.sessionCubit),
            BlocProvider<UnreadNotificationsCubit>.value(
              value: dependencies.unreadNotificationsCubit,
            ),
          ],
          child: const EliteAcademyApp(),
        ),
      ),
    ),
  );
}

void _configureAndroidPhotoPicker() {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
  try {
    final imagePickerImplementation = ImagePickerPlatform.instance;
    if (imagePickerImplementation is ImagePickerAndroid) {
      imagePickerImplementation.useAndroidPhotoPicker = true;
    }
  } catch (error, stack) {
    reportGuardedError(error, stack);
  }
}

Future<void> _configureFirebase() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    debugPrint('[NotificationDebug] FCM initialized');
  } catch (error, stack) {
    reportGuardedError(error, stack);
  }
}
