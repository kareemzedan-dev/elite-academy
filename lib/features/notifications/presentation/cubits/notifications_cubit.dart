import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/utils/pull_to_refresh.dart';
import 'package:elite_academy/features/notifications/data/services/push_notification_service.dart';
import 'package:elite_academy/features/notifications/domain/entities/notification_category.dart';
import 'package:elite_academy/features/notifications/domain/entities/notification_item.dart';
import 'package:elite_academy/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:elite_academy/features/notifications/domain/usecases/get_notifications_usecase.dart';
import 'package:elite_academy/features/notifications/domain/usecases/mark_all_notifications_read_usecase.dart';
import 'package:elite_academy/features/notifications/domain/usecases/mark_notification_read_usecase.dart';
import 'package:elite_academy/features/notifications/presentation/cubits/unread_notifications_cubit.dart';

enum NotificationsStatus { initial, loading, loaded, error }

class NotificationsState extends Equatable {
  const NotificationsState({
    this.status = NotificationsStatus.initial,
    this.selectedCategory = NotificationCategory.all,
    this.items = const [],
    this.failure,
    this.hasMore = false,
    this.page = 1,
    this.isLoadingMore = false,
  });

  final NotificationsStatus status;
  final NotificationCategory selectedCategory;
  final List<NotificationItem> items;
  final Failure? failure;
  final bool hasMore;
  final int page;
  final bool isLoadingMore;

  List<NotificationItem> get filteredItems {
    if (selectedCategory == NotificationCategory.all) return items;
    return items.where((e) => e.category == selectedCategory).toList();
  }

  bool get isEmpty =>
      status == NotificationsStatus.loaded && filteredItems.isEmpty;
  bool get isLoading => status == NotificationsStatus.loading;
  bool get hasError => status == NotificationsStatus.error;

  NotificationsState copyWith({
    NotificationsStatus? status,
    NotificationCategory? selectedCategory,
    List<NotificationItem>? items,
    Failure? failure,
    bool clearFailure = false,
    bool? hasMore,
    int? page,
    bool? isLoadingMore,
  }) {
    return NotificationsState(
      status: status ?? this.status,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      items: items ?? this.items,
      failure: clearFailure ? null : (failure ?? this.failure),
      hasMore: hasMore ?? this.hasMore,
      page: page ?? this.page,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [
        status,
        selectedCategory,
        items,
        failure,
        hasMore,
        page,
        isLoadingMore,
      ];
}

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit({
    required GetNotificationsUseCase getNotificationsUseCase,
    required MarkNotificationReadUseCase markNotificationReadUseCase,
    required MarkAllNotificationsReadUseCase markAllNotificationsReadUseCase,
    required NotificationsRepository notificationsRepository,
    required PushNotificationService pushNotificationService,
    UnreadNotificationsCubit? unreadNotificationsCubit,
  })  : _getNotificationsUseCase = getNotificationsUseCase,
        _markNotificationReadUseCase = markNotificationReadUseCase,
        _markAllNotificationsReadUseCase = markAllNotificationsReadUseCase,
        _unread = unreadNotificationsCubit,
        super(const NotificationsState()) {
    _socketSub = notificationsRepository.notificationNew.listen(_mergeIncoming);
    _fcmSub = pushNotificationService.inboxEvents.listen(_mergeIncoming);
  }

  final GetNotificationsUseCase _getNotificationsUseCase;
  final MarkNotificationReadUseCase _markNotificationReadUseCase;
  final MarkAllNotificationsReadUseCase _markAllNotificationsReadUseCase;
  final UnreadNotificationsCubit? _unread;
  StreamSubscription<NotificationItem>? _socketSub;
  StreamSubscription<NotificationItem>? _fcmSub;
  bool _refreshing = false;

  Future<void> load() async {
    emit(state.copyWith(
      status: NotificationsStatus.loading,
      clearFailure: true,
    ));
    await _fetchNotifications(silent: false, page: 1);
  }

  Future<void> refresh() {
    return runPullToRefresh(
      screen: 'Notifications',
      isBusy: () => _refreshing,
      setBusy: (busy) => _refreshing = busy,
      action: () => _fetchNotifications(silent: true, page: 1),
    );
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore) return;
    emit(state.copyWith(isLoadingMore: true));
    await _fetchNotifications(silent: true, page: state.page + 1);
  }

  Future<bool> _fetchNotifications({
    required bool silent,
    required int page,
  }) async {
    final result = await _getNotificationsUseCase(page: page, limit: 50);
    return result.fold(
      onFailure: (failure) {
        if (silent) {
          debugPrint('[PullToRefresh][Notifications] failed: $failure');
          if (!isClosed) emit(state.copyWith(isLoadingMore: false));
          return false;
        }
        emit(state.copyWith(
          status: NotificationsStatus.error,
          failure: failure,
          isLoadingMore: false,
        ));
        return false;
      },
      onSuccess: (pageResult) {
        final merged = page == 1
            ? pageResult.items
            : _mergeLists(state.items, pageResult.items);
        debugPrint(
          '[NotificationDebug] inbox loaded count=${merged.length}',
        );
        emit(state.copyWith(
          status: NotificationsStatus.loaded,
          items: merged,
          hasMore: pageResult.hasMore,
          page: page,
          isLoadingMore: false,
          clearFailure: true,
        ));
        unawaited(_unread?.refreshCount());
        return true;
      },
    );
  }

  void selectCategory(NotificationCategory category) {
    if (state.selectedCategory == category) return;
    emit(state.copyWith(selectedCategory: category));
  }

  Future<void> markAsRead(String id) async {
    debugPrint('[NotificationDebug] mark read id=$id');
    final result = await _markNotificationReadUseCase(id);
    if (result.isFailure) return;
    emit(
      state.copyWith(
        items: state.items
            .map((e) => e.id == id ? e.copyWith(isUnread: false) : e)
            .toList(),
      ),
    );
    _unread?.decrement();
  }

  Future<void> markAllAsRead() async {
    debugPrint('[NotificationDebug] mark all read');
    final result = await _markAllNotificationsReadUseCase();
    if (result.isFailure) return;
    emit(
      state.copyWith(
        items: state.items.map((e) => e.copyWith(isUnread: false)).toList(),
      ),
    );
    _unread?.clear();
  }

  void _mergeIncoming(NotificationItem incoming) {
    if (incoming.id.isEmpty || isClosed) return;
    debugPrint('[NotificationDebug] notification:new id=${incoming.id}');
    emit(state.copyWith(items: _mergeLists([incoming], state.items)));
    unawaited(_unread?.refreshCount());
  }

  List<NotificationItem> _mergeLists(
    List<NotificationItem> primary,
    List<NotificationItem> secondary,
  ) {
    final byId = <String, NotificationItem>{};
    for (final item in [...primary, ...secondary]) {
      if (item.id.isEmpty) continue;
      byId.putIfAbsent(item.id, () => item);
    }
    final list = byId.values.toList()
      ..sort((a, b) {
        final ad = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bd = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bd.compareTo(ad);
      });
    return list;
  }

  @override
  Future<void> close() {
    _socketSub?.cancel();
    _fcmSub?.cancel();
    return super.close();
  }
}
