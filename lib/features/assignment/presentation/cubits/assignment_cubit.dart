import 'dart:io';

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/utils/pull_to_refresh.dart';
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
  bool _refreshing = false;
  bool _submitInFlight = false;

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
    await _fetchAssignment(id, silent: false);
  }

  Future<void> refresh() {
    return runPullToRefresh(
      screen: 'Assignment',
      isBusy: () => _refreshing,
      setBusy: (busy) => _refreshing = busy,
      action: () async {
        final id = state.assignmentId;
        if (id == null || id.isEmpty) {
          debugPrint('[PullToRefresh][Assignment] failed: Missing assignment id');
          return false;
        }
        if (state.loadStatus == AssignmentLoadStatus.submitting) {
          return true;
        }
        return _fetchAssignment(id, silent: true);
      },
    );
  }

  Future<bool> _fetchAssignment(String id, {required bool silent}) async {
    final result = await _getAssignmentUseCase(id);
    return result.fold(
      onFailure: (failure) {
        if (silent) {
          debugPrint('[PullToRefresh][Assignment] failed: $failure');
          return false;
        }
        emit(state.copyWith(
          loadStatus: AssignmentLoadStatus.error,
          failure: failure,
        ));
        return false;
      },
      onSuccess: (model) {
        emit(state.copyWith(
          loadStatus: AssignmentLoadStatus.loaded,
          data: model.data,
          status: model.status,
          file: silent && state.file != null ? state.file : model.file,
          clearFailure: true,
        ));
        return true;
      },
    );
  }

  Future<void> pickFile() async {
    try {
      final picked = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'png', 'jpg', 'jpeg'],
      );
      if (picked?.path == null) return;
      const maxBytes = 20 * 1024 * 1024;
      final fileSize = File(picked!.path!).lengthSync();
      if (fileSize > maxBytes) {
        emit(
          state.copyWith(
            failure: const ValidationFailure(
              message: 'assignment_file_too_large',
              fieldErrors: {'file': 'assignment_file_too_large'},
            ),
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          file: AssignmentFile(name: picked.name, path: picked.path),
          clearFailure: true,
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
    if (_submitInFlight ||
        state.loadStatus == AssignmentLoadStatus.submitting) {
      return;
    }
    if (state.status == AssignmentStatus.graded) return;

    _submitInFlight = true;
    emit(state.copyWith(
      loadStatus: AssignmentLoadStatus.submitting,
      clearFailure: true,
    ));

    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        file!.path!,
        filename: file.name,
      ),
    });

    final result = await _submitAssignmentUseCase(id: id, formData: formData);
    result.fold(
      onFailure: (failure) {
        _submitInFlight = false;
        emit(state.copyWith(
          loadStatus: AssignmentLoadStatus.loaded,
          failure: failure,
        ));
      },
      onSuccess: (model) {
        _submitInFlight = false;
        emit(state.copyWith(
          loadStatus: AssignmentLoadStatus.loaded,
          data: model.data,
          status: AssignmentStatus.submitted,
          file: model.file ?? file,
        ));
      },
    );
  }

  Future<void> openGradedResult() async {
    emit(state.copyWith(status: AssignmentStatus.graded));
  }

  void backToCourseHome(void Function() navigate) => navigate();
}
