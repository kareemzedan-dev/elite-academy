import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/utils/pull_to_refresh.dart';
import 'package:elite_academy/features/support/domain/entities/static_page_entity.dart';
import 'package:elite_academy/features/support/domain/usecases/get_static_page_usecase.dart';

enum StaticPageStatus { initial, loading, loaded, error }

class StaticPageState extends Equatable {
  const StaticPageState({
    this.status = StaticPageStatus.initial,
    this.page,
    this.failure,
  });

  final StaticPageStatus status;
  final StaticPageEntity? page;
  final Failure? failure;

  bool get isLoading => status == StaticPageStatus.loading;
  bool get hasError => status == StaticPageStatus.error;

  StaticPageState copyWith({
    StaticPageStatus? status,
    StaticPageEntity? page,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return StaticPageState(
      status: status ?? this.status,
      page: page ?? this.page,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [status, page, failure];
}

class StaticPageCubit extends Cubit<StaticPageState> {
  StaticPageCubit({
    required GetStaticPageUseCase getStaticPageUseCase,
    required this.slug,
  }) : _getStaticPageUseCase = getStaticPageUseCase,
       super(const StaticPageState());

  final GetStaticPageUseCase _getStaticPageUseCase;
  final String slug;
  bool _refreshing = false;

  Future<void> load() async {
    emit(state.copyWith(status: StaticPageStatus.loading, clearFailure: true));
    await _fetch(silent: false);
  }

  Future<void> refresh() {
    final screen = slug == 'privacy' ? 'Privacy' : 'Terms';
    return runPullToRefresh(
      screen: screen,
      isBusy: () => _refreshing,
      setBusy: (busy) => _refreshing = busy,
      action: () => _fetch(silent: true, screen: screen),
    );
  }

  Future<bool> _fetch({required bool silent, String screen = 'Legal'}) async {
    final result = await _getStaticPageUseCase(slug);
    return result.fold(
      onFailure: (failure) {
        if (silent) {
          debugPrint('[PullToRefresh][$screen] failed: $failure');
          return false;
        }
        emit(state.copyWith(status: StaticPageStatus.error, failure: failure));
        return false;
      },
      onSuccess: (page) {
        emit(
          state.copyWith(
            status: StaticPageStatus.loaded,
            page: page,
            clearFailure: true,
          ),
        );
        return true;
      },
    );
  }
}
