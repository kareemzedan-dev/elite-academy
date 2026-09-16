import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/utils/pull_to_refresh.dart';
import 'package:elite_academy/features/instructor/domain/entities/instructor_analytics_entity.dart';
import 'package:elite_academy/features/instructor/domain/usecases/get_instructor_analytics_usecase.dart';

enum InstructorAnalyticsStatus { loading, loaded, error }

class InstructorAnalyticsState extends Equatable {
  const InstructorAnalyticsState({
    this.status = InstructorAnalyticsStatus.loading,
    this.bundle,
    this.failure,
  });

  final InstructorAnalyticsStatus status;
  final InstructorAnalyticsBundle? bundle;
  final Failure? failure;

  InstructorAnalyticsState copyWith({
    InstructorAnalyticsStatus? status,
    InstructorAnalyticsBundle? bundle,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return InstructorAnalyticsState(
      status: status ?? this.status,
      bundle: bundle ?? this.bundle,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [status, bundle, failure];
}

class InstructorAnalyticsCubit extends Cubit<InstructorAnalyticsState> {
  InstructorAnalyticsCubit({
    required GetInstructorAnalyticsUseCase getInstructorAnalyticsUseCase,
  })  : _getInstructorAnalyticsUseCase = getInstructorAnalyticsUseCase,
        super(const InstructorAnalyticsState()) {
    load();
  }

  final GetInstructorAnalyticsUseCase _getInstructorAnalyticsUseCase;
  bool _refreshing = false;

  Future<void> load() async {
    emit(const InstructorAnalyticsState());
    await _fetch(silent: false);
  }

  Future<void> refresh() {
    return runPullToRefresh(
      screen: 'InstructorAnalytics',
      isBusy: () => _refreshing,
      setBusy: (busy) => _refreshing = busy,
      action: () => _fetch(silent: true),
    );
  }

  Future<bool> _fetch({required bool silent}) async {
    final result = await _getInstructorAnalyticsUseCase();
    return result.fold(
      onFailure: (failure) {
        if (silent) {
          debugPrint('[PullToRefresh][InstructorAnalytics] failed: $failure');
          return false;
        }
        emit(
          InstructorAnalyticsState(
            status: InstructorAnalyticsStatus.error,
            failure: failure,
          ),
        );
        return false;
      },
      onSuccess: (bundle) {
        emit(
          InstructorAnalyticsState(
            status: InstructorAnalyticsStatus.loaded,
            bundle: bundle,
          ),
        );
        return true;
      },
    );
  }
}
