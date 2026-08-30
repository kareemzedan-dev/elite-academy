import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/features/notifications/domain/entities/notification_category.dart';
import 'package:elite_academy/features/notifications/domain/entities/notification_item.dart';
import 'package:elite_academy/features/notifications/domain/usecases/get_notifications_usecase.dart';
import 'package:elite_academy/features/notifications/domain/usecases/mark_all_notifications_read_usecase.dart';
import 'package:elite_academy/features/notifications/domain/usecases/mark_notification_read_usecase.dart';

enum NotificationsStatus { initial, loading, loaded, error }

class NotificationsState extends Equatable {
  const NotificationsState({
    this.status = NotificationsStatus.initial,
    this.selectedCategory = NotificationCategory.all,
    this.items = const [],
    this.failure,
  });

  final NotificationsStatus status;
  final NotificationCategory selectedCategory;
  final List<NotificationItem> items;
  final Failure? failure;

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
  }) {
    return NotificationsState(
      status: status ?? this.status,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      items: items ?? this.items,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [status, selectedCategory, items, failure];
}

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit({
    required GetNotificationsUseCase getNotificationsUseCase,
    required MarkNotificationReadUseCase markNotificationReadUseCase,
    required MarkAllNotificationsReadUseCase markAllNotificationsReadUseCase,
  })  : _getNotificationsUseCase = getNotificationsUseCase,
        _markNotificationReadUseCase = markNotificationReadUseCase,
        _markAllNotificationsReadUseCase = markAllNotificationsReadUseCase,
        super(const NotificationsState());

  final GetNotificationsUseCase _getNotificationsUseCase;
  final MarkNotificationReadUseCase _markNotificationReadUseCase;
  final MarkAllNotificationsReadUseCase _markAllNotificationsReadUseCase;

  Future<void> load() async {
    emit(state.copyWith(
      status: NotificationsStatus.loading,
      clearFailure: true,
    ));

    final result = await _getNotificationsUseCase();
    result.fold(
      onFailure: (failure) => emit(state.copyWith(
        status: NotificationsStatus.error,
        failure: failure,
      )),
      onSuccess: (items) => emit(state.copyWith(
        status: NotificationsStatus.loaded,
        items: items,
      )),
    );
  }

  void selectCategory(NotificationCategory category) {
    if (state.selectedCategory == category) return;
    emit(state.copyWith(selectedCategory: category));
  }

  Future<void> markAsRead(String id) async {
    final result = await _markNotificationReadUseCase(id);
    if (result.isFailure) return;
    emit(
      state.copyWith(
        items: state.items
            .map(
              (e) => e.id == id
                  ? NotificationItem(
                      id: e.id,
                      titleKey: e.titleKey,
                      bodyKey: e.bodyKey,
                      timeLabel: e.timeLabel,
                      category: e.category,
                      isUnread: false,
                    )
                  : e,
            )
            .toList(),
      ),
    );
  }

  Future<void> markAllAsRead() async {
    final result = await _markAllNotificationsReadUseCase();
    if (result.isFailure) return;
    emit(
      state.copyWith(
        items: state.items
            .map(
              (e) => NotificationItem(
                id: e.id,
                titleKey: e.titleKey,
                bodyKey: e.bodyKey,
                timeLabel: e.timeLabel,
                category: e.category,
              ),
            )
            .toList(),
      ),
    );
  }
}
