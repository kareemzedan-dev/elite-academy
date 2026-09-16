import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/utils/pull_to_refresh.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_conversation.dart';
import 'package:elite_academy/features/chat/domain/repositories/chat_repository.dart';
import 'package:elite_academy/features/chat/domain/usecases/get_chat_inbox_usecase.dart';

enum ChatInboxTab { support, services, instructors }

class ChatInboxState extends Equatable {
  const ChatInboxState({
    this.status = ChatInboxStatus.initial,
    this.tab = ChatInboxTab.support,
    this.inbox = const ChatInbox(),
    this.failure,
  });

  final ChatInboxStatus status;
  final ChatInboxTab tab;
  final ChatInbox inbox;
  final Failure? failure;

  int get totalUnread => inbox.totalUnread;

  List<ChatConversation> get visibleConversations {
    switch (tab) {
      case ChatInboxTab.support:
        final support = inbox.support;
        return support == null ? const [] : [support];
      case ChatInboxTab.services:
        return inbox.service;
      case ChatInboxTab.instructors:
        return inbox.instructor;
    }
  }

  ChatInboxState copyWith({
    ChatInboxStatus? status,
    ChatInboxTab? tab,
    ChatInbox? inbox,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return ChatInboxState(
      status: status ?? this.status,
      tab: tab ?? this.tab,
      inbox: inbox ?? this.inbox,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [status, tab, inbox, failure];
}

enum ChatInboxStatus { initial, loading, loaded, error }

class ChatInboxCubit extends Cubit<ChatInboxState> {
  ChatInboxCubit({
    required GetChatInboxUseCase getChatInboxUseCase,
    required ChatRepository chatRepository,
  })  : _getChatInboxUseCase = getChatInboxUseCase,
        _repository = chatRepository,
        super(const ChatInboxState());

  final GetChatInboxUseCase _getChatInboxUseCase;
  final ChatRepository _repository;
  StreamSubscription<ChatConversation>? _updatesSub;
  bool _refreshing = false;

  Future<void> load() async {
    emit(state.copyWith(status: ChatInboxStatus.loading, clearFailure: true));
    await _repository.connectRealtime();
    _listenUpdates();

    final result = await _getChatInboxUseCase();
    result.fold(
      onFailure: (failure) => emit(state.copyWith(
        status: ChatInboxStatus.error,
        failure: failure,
      )),
      onSuccess: (inbox) => emit(state.copyWith(
        status: ChatInboxStatus.loaded,
        inbox: inbox,
        clearFailure: true,
      )),
    );
  }

  Future<void> refresh() {
    return runPullToRefresh(
      screen: 'ChatInbox',
      isBusy: () => _refreshing,
      setBusy: (busy) => _refreshing = busy,
      action: () async {
        await _repository.connectRealtime();
        final result = await _getChatInboxUseCase();
        return result.fold(
          onFailure: (failure) {
            debugPrint('[PullToRefresh][ChatInbox] failed: $failure');
            return false;
          },
          onSuccess: (inbox) {
            if (!isClosed) {
              emit(state.copyWith(
                status: ChatInboxStatus.loaded,
                inbox: inbox,
                clearFailure: true,
              ));
            }
            return true;
          },
        );
      },
    );
  }

  void selectTab(ChatInboxTab tab) {
    if (tab == state.tab) return;
    emit(state.copyWith(tab: tab));
  }

  void _listenUpdates() {
    _updatesSub ??= _repository.conversationUpdated.listen(_onUpdated);
  }

  void _onUpdated(ChatConversation incoming) {
    if (incoming.id.isEmpty || isClosed) return;
    final inbox = state.inbox;

    if (inbox.support?.id == incoming.id) {
      emit(state.copyWith(
        inbox: ChatInbox(
          support: inbox.support!.mergedWithUpdate(incoming),
          instructor: inbox.instructor,
          service: inbox.service,
        ),
      ));
      return;
    }

    final instructorIndex =
        inbox.instructor.indexWhere((c) => c.id == incoming.id);
    if (instructorIndex >= 0) {
      final next = [...inbox.instructor];
      next[instructorIndex] = next[instructorIndex].mergedWithUpdate(incoming);
      emit(state.copyWith(
        inbox: ChatInbox(
          support: inbox.support,
          instructor: next,
          service: inbox.service,
        ),
      ));
      return;
    }

    final serviceIndex = inbox.service.indexWhere((c) => c.id == incoming.id);
    if (serviceIndex >= 0) {
      final next = [...inbox.service];
      next[serviceIndex] = next[serviceIndex].mergedWithUpdate(incoming);
      emit(state.copyWith(
        inbox: ChatInbox(
          support: inbox.support,
          instructor: inbox.instructor,
          service: next,
        ),
      ));
      return;
    }

    // Unknown id: do not guess Support vs Instructor vs Service.
    unawaited(refresh());
  }

  @override
  Future<void> close() {
    _updatesSub?.cancel();
    return super.close();
  }
}
