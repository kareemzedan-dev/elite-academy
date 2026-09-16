import 'package:elite_academy/core/navigation/app_navigator.dart';
import 'package:elite_academy/core/navigation/app_routes.dart';
import 'package:elite_academy/core/network/token_storage.dart';
import 'package:elite_academy/features/authentication/domain/usecases/logout_usecase.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/session_cubit.dart';
import 'package:elite_academy/features/chat/domain/repositories/chat_repository.dart';
import 'package:elite_academy/features/notifications/data/services/push_notification_service.dart';

/// Single place to tear down JWT, Socket.IO, and FCM without retry loops.
class AuthSessionCleanup {
  AuthSessionCleanup({
    required TokenStorage tokenStorage,
    required SessionCubit sessionCubit,
    required ChatRepository chatRepository,
    required PushNotificationService pushNotificationService,
    required LogoutUseCase logoutUseCase,
  })  : _tokenStorage = tokenStorage,
        _sessionCubit = sessionCubit,
        _chatRepository = chatRepository,
        _push = pushNotificationService,
        _logoutUseCase = logoutUseCase;

  final TokenStorage _tokenStorage;
  final SessionCubit _sessionCubit;
  final ChatRepository _chatRepository;
  final PushNotificationService _push;
  final LogoutUseCase _logoutUseCase;

  bool _busy = false;

  /// User-initiated logout (or delete-account). Calls backend while JWT is valid.
  Future<void> signOut({bool navigateToLogin = true}) async {
    if (_busy) return;
    _busy = true;
    try {
      await _chatRepository.disconnectRealtime();
      final deviceToken = await _push.registeredToken;
      await _logoutUseCase(deviceToken: deviceToken);
      await _push.shutdownAfterLogout(unregisterFromBackend: false);
      _sessionCubit.clear();
      if (navigateToLogin) _goToLogin();
    } finally {
      _busy = false;
    }
  }

  /// 401 on an authenticated request — never call logout API (loop risk).
  Future<void> handleUnauthorized() async {
    if (_busy) return;
    if (!_tokenStorage.hasToken) return;
    _busy = true;
    try {
      await _chatRepository.disconnectRealtime();
      await _push.shutdownAfterLogout(unregisterFromBackend: false);
      await _tokenStorage.clear();
      _sessionCubit.clear();
      _goToLogin();
    } finally {
      _busy = false;
    }
  }

  void _goToLogin() {
    final navigator = AppNavigator.key.currentState;
    if (navigator == null) return;
    navigator.pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }
}
