import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/session_cubit.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/session_state.dart';
import 'package:elite_academy/features/chat/domain/repositories/chat_repository.dart';
import 'package:elite_academy/features/notifications/data/services/push_notification_service.dart';
import 'package:elite_academy/features/notifications/domain/entities/notification_item.dart';
import 'package:elite_academy/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:elite_academy/features/notifications/domain/usecases/get_unread_notifications_count_usecase.dart';
import 'package:elite_academy/features/notifications/presentation/notification_router.dart';

class UnreadNotificationsState extends Equatable {
  const UnreadNotificationsState({this.count = 0});

  final int count;

  @override
  List<Object?> get props => [count];
}

class UnreadNotificationsCubit extends Cubit<UnreadNotificationsState> {
  UnreadNotificationsCubit({
    required GetUnreadNotificationsCountUseCase getUnreadCountUseCase,
    required SessionCubit sessionCubit,
    required NotificationsRepository notificationsRepository,
    required ChatRepository chatRepository,
    required PushNotificationService pushNotificationService,
  })  : _getUnreadCountUseCase = getUnreadCountUseCase,
        _sessionCubit = sessionCubit,
        _notificationsRepository = notificationsRepository,
        _chatRepository = chatRepository,
        _push = pushNotificationService,
        super(const UnreadNotificationsState()) {
    _sessionSub = _sessionCubit.stream.listen(_onSession);
    _socketSub = _notificationsRepository.notificationNew.listen(_onIncoming);
    _fcmSub = _push.inboxEvents.listen(_onIncoming);
    _tapSub = _push.tapEvents.listen((item) {
      unawaited(NotificationRouter.handleLaunch(item));
    });
    unawaited(_sync(_sessionCubit.state));
  }

  final GetUnreadNotificationsCountUseCase _getUnreadCountUseCase;
  final SessionCubit _sessionCubit;
  final NotificationsRepository _notificationsRepository;
  final ChatRepository _chatRepository;
  final PushNotificationService _push;

  StreamSubscription<SessionState>? _sessionSub;
  StreamSubscription<NotificationItem>? _socketSub;
  StreamSubscription<NotificationItem>? _fcmSub;
  StreamSubscription<NotificationItem>? _tapSub;

  Future<void> refreshCount() async {
    if (!_sessionCubit.state.isAuthenticated) {
      emit(const UnreadNotificationsState());
      return;
    }
    final result = await _getUnreadCountUseCase();
    result.fold(
      onFailure: (failure) {
        debugPrint('[NotificationDebug] unread count failed $failure');
      },
      onSuccess: (count) {
        debugPrint('[NotificationDebug] unread count=$count');
        if (!isClosed) emit(UnreadNotificationsState(count: count));
      },
    );
  }

  void decrement() {
    if (state.count <= 0) return;
    emit(UnreadNotificationsState(count: state.count - 1));
  }

  void clear() => emit(const UnreadNotificationsState());

  Future<void> _onSession(SessionState session) => _sync(session);

  Future<void> _sync(SessionState session) async {
    if (session.status == SessionStatus.unauthenticated ||
        session.status == SessionStatus.guest) {
      await _chatRepository.disconnectRealtime();
      await _push.stop();
      emit(const UnreadNotificationsState());
      return;
    }
    if (!session.isAuthenticated) return;
    await _push.start();
    await _chatRepository.connectRealtime();
    await refreshCount();
  }

  void _onIncoming(NotificationItem item) {
    if (item.id.isEmpty) return;
    debugPrint(
      '[NotificationDebug] notification received type=${item.type}',
    );
    unawaited(_push.showIncoming(item));
    unawaited(refreshCount());
  }

  @override
  Future<void> close() {
    _sessionSub?.cancel();
    _socketSub?.cancel();
    _fcmSub?.cancel();
    _tapSub?.cancel();
    return super.close();
  }
}
