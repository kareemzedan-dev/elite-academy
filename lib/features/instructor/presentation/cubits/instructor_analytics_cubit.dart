import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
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

  Future<void> load() async {
    emit(const InstructorAnalyticsState());
    final result = await _getInstructorAnalyticsUseCase();
    result.fold(
      onFailure: (failure) => emit(
        InstructorAnalyticsState(
          status: InstructorAnalyticsStatus.error,
          failure: failure,
        ),
      ),
      onSuccess: (bundle) => emit(
        InstructorAnalyticsState(
          status: InstructorAnalyticsStatus.loaded,
          bundle: bundle,
        ),
      ),
    );
  }
}
