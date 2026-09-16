import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/utils/pull_to_refresh.dart';
import 'package:elite_academy/features/support/domain/entities/faq_entity.dart';
import 'package:elite_academy/features/support/domain/entities/support_models.dart';
import 'package:elite_academy/features/support/domain/usecases/get_faqs_usecase.dart';

enum FaqsStatus { initial, loading, loaded, error }

class FaqsState extends Equatable {
  const FaqsState({
    this.status = FaqsStatus.initial,
    this.items = const [],
    this.expandedIndex = 0,
    this.failure,
  });

  final FaqsStatus status;
  final List<FaqItem> items;
  final int? expandedIndex;
  final Failure? failure;

  bool get isLoading => status == FaqsStatus.loading;
  bool get hasError => status == FaqsStatus.error;
  bool get isEmpty => status == FaqsStatus.loaded && items.isEmpty;

  FaqsState copyWith({
    FaqsStatus? status,
    List<FaqItem>? items,
    int? expandedIndex,
    bool clearExpanded = false,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return FaqsState(
      status: status ?? this.status,
      items: items ?? this.items,
      expandedIndex: clearExpanded
          ? null
          : (expandedIndex ?? this.expandedIndex),
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [status, items, expandedIndex, failure];
}

class FaqsCubit extends Cubit<FaqsState> {
  FaqsCubit({required GetFaqsUseCase getFaqsUseCase})
    : _getFaqsUseCase = getFaqsUseCase,
      super(const FaqsState());

  final GetFaqsUseCase _getFaqsUseCase;
  bool _refreshing = false;

  Future<void> load() async {
    emit(state.copyWith(status: FaqsStatus.loading, clearFailure: true));
    await _fetchFaqs(silent: false);
  }

  Future<void> refresh() {
    return runPullToRefresh(
      screen: 'Faqs',
      isBusy: () => _refreshing,
      setBusy: (busy) => _refreshing = busy,
      action: () => _fetchFaqs(silent: true),
    );
  }

  Future<bool> _fetchFaqs({required bool silent}) async {
    final result = await _getFaqsUseCase();
    return result.fold(
      onFailure: (failure) {
        if (silent) {
          debugPrint('[PullToRefresh][Faqs] failed: $failure');
          return false;
        }
        emit(state.copyWith(status: FaqsStatus.error, failure: failure));
        return false;
      },
      onSuccess: (faqs) {
        final sorted = List<FaqEntity>.from(faqs)
          ..sort((a, b) => a.order.compareTo(b.order));
        emit(
          state.copyWith(
            status: FaqsStatus.loaded,
            items: sorted.map(_mapFaq).toList(),
            expandedIndex: silent
                ? state.expandedIndex
                : (sorted.isEmpty ? null : 0),
            clearFailure: true,
          ),
        );
        return true;
      },
    );
  }

  void toggle(int index) {
    if (state.expandedIndex == index) {
      emit(state.copyWith(clearExpanded: true));
    } else {
      emit(state.copyWith(expandedIndex: index));
    }
  }

  FaqItem _mapFaq(FaqEntity entity) {
    return FaqItem(questionKey: entity.question, answerKey: entity.answer);
  }
}
