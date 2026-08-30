import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/features/orders/domain/usecases/create_free_edit_request_usecase.dart';

class FreeEditRequestState extends Equatable {
  const FreeEditRequestState({
    this.freeEditsRemaining = 5,
    this.description = '',
    this.submitting = false,
    this.failure,
  });

  final int freeEditsRemaining;
  final String description;
  final bool submitting;
  final Failure? failure;

  bool get canSubmit => description.trim().isNotEmpty && !submitting;

  FreeEditRequestState copyWith({
    String? description,
    bool? submitting,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return FreeEditRequestState(
      freeEditsRemaining: freeEditsRemaining,
      description: description ?? this.description,
      submitting: submitting ?? this.submitting,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props =>
      [freeEditsRemaining, description, submitting, failure];
}

class FreeEditRequestCubit extends Cubit<FreeEditRequestState> {
  FreeEditRequestCubit({
    required CreateFreeEditRequestUseCase createFreeEditRequestUseCase,
    required this.orderId,
    int freeEditsRemaining = 5,
  })  : _createFreeEditRequestUseCase = createFreeEditRequestUseCase,
        super(FreeEditRequestState(freeEditsRemaining: freeEditsRemaining));

  final CreateFreeEditRequestUseCase _createFreeEditRequestUseCase;
  final String orderId;

  void updateDescription(String value) {
    emit(state.copyWith(description: value, clearFailure: true));
  }

  Future<bool> submit() async {
    if (!state.canSubmit) return false;
    emit(state.copyWith(submitting: true, clearFailure: true));
    final result = await _createFreeEditRequestUseCase(
      orderId: orderId,
      description: state.description.trim(),
    );
    return result.fold(
      onFailure: (failure) {
        emit(state.copyWith(submitting: false, failure: failure));
        return false;
      },
      onSuccess: (_) {
        emit(state.copyWith(submitting: false));
        return true;
      },
    );
  }
}
