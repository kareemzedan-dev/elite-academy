import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:elite_academy/features/authentication/domain/repositories/auth_repository.dart';
import 'package:elite_academy/core/network/token_storage.dart';
import 'package:elite_academy/features/notifications/data/models/notification_model.dart';
import 'package:elite_academy/features/notifications/domain/entities/notification_item.dart';
import 'package:elite_academy/firebase_options.dart';

const _androidChannelId = 'elite_academy_notifications';
const _prefsFcmTokenKey = 'fcm_registered_token';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint(
    '[NotificationDebug] background message id=${message.messageId} '
    'type=${message.data['type']}',
  );
  // OS already displays a notification payload. Data-only messages do not.
  if (message.notification != null) return;
  await _showBackgroundDataMessage(message);
}

Future<void> _showBackgroundDataMessage(RemoteMessage message) async {
  final plugin = FlutterLocalNotificationsPlugin();
  const androidInit = AndroidInitializationSettings('@drawable/ic_stat_notify');
  await plugin.initialize(
    const InitializationSettings(
      android: androidInit,
      iOS: DarwinInitializationSettings(),
    ),
  );
  const channel = AndroidNotificationChannel(
    _androidChannelId,
    'Elite Academy',
    description: 'App notifications',
    importance: Importance.high,
  );
  await plugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);

  final data = Map<String, dynamic>.from(message.data);
  final title = (data['title'] ?? 'Elite Academy').toString();
  final body = (data['message'] ?? data['body'] ?? '').toString();
  if (title.trim().isEmpty && body.trim().isEmpty) return;
  final id = (data['id'] ?? data['_id'] ?? message.messageId ?? title).hashCode;
  await plugin.show(
    id,
    title,
    body,
    const NotificationDetails(
      android: AndroidNotificationDetails(
        _androidChannelId,
        'Elite Academy',
        channelDescription: 'App notifications',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@drawable/ic_stat_notify',
        playSound: true,
        enableVibration: true,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
        presentBadge: true,
      ),
    ),
  );
}

class PushNotificationService {
  PushNotificationService({
    required AuthRepository authRepository,
    required TokenStorage tokenStorage,
  })  : _authRepository = authRepository,
        _tokenStorage = tokenStorage;

  final AuthRepository _authRepository;
  final TokenStorage _tokenStorage;
  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();
  final _inboxController = StreamController<NotificationItem>.broadcast();
  final _tapController = StreamController<NotificationItem>.broadcast();
  final Set<String> _shownIds = {};

  StreamSubscription<RemoteMessage>? _foregroundSub;
  StreamSubscription<RemoteMessage>? _openedSub;
  StreamSubscription<String>? _tokenSub;
  bool _initialized = false;

  Stream<NotificationItem> get inboxEvents => _inboxController.stream;
  Stream<NotificationItem> get tapEvents => _tapController.stream;

  Future<String?> get registeredToken async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_prefsFcmTokenKey);
  }

  Future<void> initializeFirebase() async {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    debugPrint('[NotificationDebug] FCM initialized');
  }

  Future<void> start() async {
    if (_initialized) {
      await _registerCurrentToken();
      return;
    }
    await _initLocalNotifications();

    final messaging = FirebaseMessaging.instance;
    await messaging.setForegroundNotificationPresentationOptions(
      alert: false,
      badge: true,
      sound: false,
    );

    final settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    debugPrint(
      '[NotificationDebug] permission=${settings.authorizationStatus}',
    );

    if (Platform.isAndroid) {
      await _local
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    }

    await _registerCurrentToken();
    _tokenSub?.cancel();
    _tokenSub = messaging.onTokenRefresh.listen((token) async {
      debugPrint('[NotificationDebug] token refreshed');
      await _registerToken(token);
    });

    _foregroundSub?.cancel();
    _foregroundSub = FirebaseMessaging.onMessage.listen(_onForeground);

    _openedSub?.cancel();
    _openedSub = FirebaseMessaging.onMessageOpenedApp.listen((message) {
      debugPrint('[NotificationDebug] notification opened');
      final item = _fromRemoteMessage(message);
      if (item != null) _tapController.add(item);
    });

    final initial = await messaging.getInitialMessage();
    if (initial != null) {
      debugPrint('[NotificationDebug] notification opened');
      final item = _fromRemoteMessage(initial);
      if (item != null) {
        scheduleMicrotask(() => _tapController.add(item));
      }
    }

    _initialized = true;
  }

  Future<void> stop() async {
    await _foregroundSub?.cancel();
    await _openedSub?.cancel();
    await _tokenSub?.cancel();
    _foregroundSub = null;
    _openedSub = null;
    _tokenSub = null;
    _initialized = false;
  }

  /// Logout / 401: drop local FCM state. Unregister while JWT is still valid.
  Future<void> shutdownAfterLogout({bool unregisterFromBackend = true}) async {
    if (unregisterFromBackend) {
      try {
        await unregisterFromBackendCall();
      } catch (_) {}
    }
    try {
      await FirebaseMessaging.instance.deleteToken();
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsFcmTokenKey);
    await stop();
  }

  Future<void> unregisterFromBackendCall() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_prefsFcmTokenKey);
    if (token == null || token.isEmpty) return;
    await _authRepository.unregisterDeviceToken(token: token);
    await prefs.remove(_prefsFcmTokenKey);
  }

  Future<void> _initLocalNotifications() async {
    const android = AndroidInitializationSettings('@drawable/ic_stat_notify');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _local.initialize(
      const InitializationSettings(android: android, iOS: ios),
      onDidReceiveNotificationResponse: (response) {
        debugPrint('[NotificationDebug] notification opened');
        final item = _fromPayload(response.payload);
        if (item != null) _tapController.add(item);
      },
    );

    const channel = AndroidNotificationChannel(
      _androidChannelId,
      'Elite Academy',
      description: 'App notifications',
      importance: Importance.high,
    );
    await _local
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  Future<void> _registerCurrentToken() async {
    final token = await FirebaseMessaging.instance.getToken();
    if (token == null || token.isEmpty) {
      debugPrint('[NotificationDebug] token=missing');
      return;
    }
    debugPrint(
      '[NotificationDebug] token=len=${token.length} prefix=${token.substring(0, token.length < 8 ? token.length : 8)}',
    );
    await _registerToken(token);
  }

  Future<void> _registerToken(String token) async {
    if (_tokenStorage.isGuest || !_tokenStorage.hasToken) return;
    final prefs = await SharedPreferences.getInstance();
    final previous = prefs.getString(_prefsFcmTokenKey);
    if (previous == token) {
      // Already registered this token for the current backend session.
      return;
    }
    final platform = Platform.isIOS ? 'ios' : 'android';
    final deviceId = await _tokenStorage.ensureDeviceId();
    final result = await _authRepository.registerDeviceToken(
      token: token,
      platform: platform,
      deviceId: deviceId,
    );
    if (result.isFailure) {
      debugPrint(
        '[NotificationDebug] token register failed ${result.failureOrNull}',
      );
      return;
    }
    await prefs.setString(_prefsFcmTokenKey, token);
    debugPrint('[NotificationDebug] token registered');
  }

  Future<void> _onForeground(RemoteMessage message) async {
    debugPrint(
      '[NotificationDebug] foreground message id=${message.messageId}',
    );
    final item = _fromRemoteMessage(message);
    if (item == null) return;
    debugPrint(
      '[NotificationDebug] notification received type=${item.type}',
    );
    _inboxController.add(item);
    await _showLocal(item);
  }

  Future<void> _showLocal(NotificationItem item) async {
    if (!_initialized) {
      await _initLocalNotifications();
    }
    if (item.id.isNotEmpty && _shownIds.contains(item.id)) return;
    if (item.id.isNotEmpty) {
      _shownIds.add(item.id);
      if (_shownIds.length > 80) {
        _shownIds.remove(_shownIds.first);
      }
    }
    final title = item.titleKey.trim().isEmpty ? 'Elite Academy' : item.titleKey;
    final body = item.bodyKey.trim();
    debugPrint('[NotificationDebug] showing local notification id=${item.id}');
    await _local.show(
      item.id.hashCode,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _androidChannelId,
          'Elite Academy',
          channelDescription: 'App notifications',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@drawable/ic_stat_notify',
          playSound: true,
          enableVibration: true,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentSound: true,
          presentBadge: true,
        ),
      ),
      payload: jsonEncode({
        'id': item.id,
        'type': item.type,
        'title': item.titleKey,
        'message': item.bodyKey,
        'relatedEntityType': item.relatedEntityType,
        'relatedEntityId': item.relatedEntityId,
      }),
    );
  }

  NotificationItem? _fromRemoteMessage(RemoteMessage message) {
    final data = Map<String, dynamic>.from(message.data);
    data['_id'] ??= data['id'] ?? message.messageId;
    if (message.notification != null) {
      data['title'] ??= message.notification!.title;
      data['message'] ??= message.notification!.body;
      data['body'] ??= message.notification!.body;
    }
    try {
      final item = NotificationModel.fromJson(data);
      if (item.id.isEmpty &&
          item.titleKey.isEmpty &&
          item.bodyKey.isEmpty) {
        return null;
      }
      return item;
    } catch (_) {
      return null;
    }
  }

  NotificationItem? _fromPayload(String? payload) {
    if (payload == null || payload.isEmpty) return null;
    try {
      final map = jsonDecode(payload);
      if (map is Map) {
        return NotificationModel.fromJson(Map<String, dynamic>.from(map));
      }
    } catch (_) {}
    return null;
  }

  bool get isInitialized => _initialized;

  /// Tray alert for inbox events (socket `notification:new` or FCM).
  /// Deduped by backend notification id so FCM + socket do not double-show.
  Future<void> showIncoming(NotificationItem item) => _showLocal(item);
}
