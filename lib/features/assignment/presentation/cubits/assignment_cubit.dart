import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/features/assignment/domain/entities/assignment_models.dart';
import 'package:elite_academy/features/assignment/domain/usecases/get_assignment_usecase.dart';
import 'package:elite_academy/features/assignment/domain/usecases/submit_assignment_usecase.dart';

enum AssignmentLoadStatus { initial, loading, loaded, error, submitting }

class AssignmentState extends Equatable {
  const AssignmentState({
    this.loadStatus = AssignmentLoadStatus.initial,
    this.data,
    this.status = AssignmentStatus.upload,
    this.file,
    this.assignmentId,
    this.failure,
  });

  final AssignmentLoadStatus loadStatus;
  final AssignmentData? data;
  final AssignmentStatus status;
  final AssignmentFile? file;
  final String? assignmentId;
  final Failure? failure;

  bool get canSubmit =>
      file != null &&
      file!.path != null &&
      status == AssignmentStatus.upload &&
      loadStatus != AssignmentLoadStatus.submitting;

  bool get isLoading => loadStatus == AssignmentLoadStatus.loading;
  bool get hasError => loadStatus == AssignmentLoadStatus.error;

  AssignmentState copyWith({
    AssignmentLoadStatus? loadStatus,
    AssignmentData? data,
    AssignmentStatus? status,
    AssignmentFile? file,
    String? assignmentId,
    Failure? failure,
    bool clearFile = false,
    bool clearFailure = false,
  }) {
    return AssignmentState(
      loadStatus: loadStatus ?? this.loadStatus,
      data: data ?? this.data,
      status: status ?? this.status,
      file: clearFile ? null : (file ?? this.file),
      assignmentId: assignmentId ?? this.assignmentId,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props =>
      [loadStatus, data, status, file, assignmentId, failure];
}

class AssignmentCubit extends Cubit<AssignmentState> {
  AssignmentCubit({
    required GetAssignmentUseCase getAssignmentUseCase,
    required SubmitAssignmentUseCase submitAssignmentUseCase,
    required String assignmentId,
  })  : _getAssignmentUseCase = getAssignmentUseCase,
        _submitAssignmentUseCase = submitAssignmentUseCase,
        super(AssignmentState(assignmentId: assignmentId));

  final GetAssignmentUseCase _getAssignmentUseCase;
  final SubmitAssignmentUseCase _submitAssignmentUseCase;

  Future<void> load() async {
    final id = state.assignmentId;
    if (id == null || id.isEmpty) {
      emit(state.copyWith(
        loadStatus: AssignmentLoadStatus.error,
        failure: const UnknownFailure(message: 'Missing assignment id'),
      ));
      return;
    }

    emit(state.copyWith(
      loadStatus: AssignmentLoadStatus.loading,
      clearFailure: true,
    ));

    final result = await _getAssignmentUseCase(id);
    result.fold(
      onFailure: (failure) => emit(state.copyWith(
        loadStatus: AssignmentLoadStatus.error,
        failure: failure,
      )),
      onSuccess: (model) => emit(state.copyWith(
        loadStatus: AssignmentLoadStatus.loaded,
        data: model.data,
        status: model.status,
        file: model.file,
      )),
    );
  }

  Future<void> pickFile() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );
      if (picked == null) return;
      emit(
        state.copyWith(
          file: AssignmentFile(name: picked.name, path: picked.path),
        ),
      );
    } catch (_) {
      // Keep UI silent; user can retry.
    }
  }

  void clearFile() {
    emit(state.copyWith(clearFile: true));
  }

  void startReplace() {
    emit(
      state.copyWith(
        status: AssignmentStatus.upload,
        clearFile: true,
      ),
    );
  }

  Future<void> submit() async {
    final id = state.assignmentId;
    final file = state.file;
    if (id == null || file?.path == null) return;

    emit(state.copyWith(loadStatus: AssignmentLoadStatus.submitting));

    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        file!.path!,
        filename: file.name,
      ),
    });

    final result = await _submitAssignmentUseCase(id: id, formData: formData);
    result.fold(
      onFailure: (failure) => emit(state.copyWith(
        loadStatus: AssignmentLoadStatus.loaded,
        failure: failure,
      )),
      onSuccess: (model) => emit(state.copyWith(
        loadStatus: AssignmentLoadStatus.loaded,
        data: model.data,
        status: AssignmentStatus.submitted,
        file: model.file ?? file,
      )),
    );
  }

  Future<void> openGradedResult() async {
    emit(state.copyWith(status: AssignmentStatus.graded));
  }

  void backToCourseHome(void Function() navigate) => navigate();
}
