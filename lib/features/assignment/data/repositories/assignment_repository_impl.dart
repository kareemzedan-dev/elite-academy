import 'package:dio/dio.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/core/storage/assessment_progress_store.dart';
import 'package:elite_academy/features/assignment/data/datasources/assignment_remote_data_source.dart';
import 'package:elite_academy/features/assignment/data/models/assignment_model.dart';
import 'package:elite_academy/features/assignment/domain/entities/assignment_models.dart';
import 'package:elite_academy/features/assignment/domain/repositories/assignment_repository.dart';

class AssignmentRepositoryImpl implements AssignmentRepository {
  AssignmentRepositoryImpl({
    required AssignmentRemoteDataSource remote,
    required AssessmentProgressStore progressStore,
  })  : _remote = remote,
        _progressStore = progressStore;

  final AssignmentRemoteDataSource _remote;
  final AssessmentProgressStore _progressStore;

  @override
  Future<Result<AssignmentModel>> getAssignment(String id) async {
    try {
      final assignment = await _remote.getAssignment(id);
      if (assignment.submissionId != null &&
          assignment.submissionId!.isNotEmpty) {
        await _progressStore.saveAssignmentSubmission(
          assignmentId: id,
          submissionId: assignment.submissionId!,
          status: assignment.status,
        );
        return Success(assignment);
      }

      final savedId = await _progressStore.assignmentSubmissionId(id);
      if (savedId == null) return Success(assignment);

      try {
        final submission = await _remote.getSubmission(savedId);
        await _progressStore.saveAssignmentSubmission(
          assignmentId: id,
          submissionId: submission.submissionId ?? savedId,
          status: submission.status,
        );
        return Success(_mergeAssignment(assignment, submission));
      } on ApiException catch (e) {
        if (e.failure is NotFoundFailure) {
          await _progressStore.clearAssignment(id);
        }
        return Success(assignment);
      } catch (_) {
        return Success(assignment);
      }
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<AssignmentModel>> submitAssignment({
    required String id,
    required FormData formData,
  }) async {
    try {
      final model = await _remote.submitAssignment(id: id, formData: formData);
      final submissionId = model.submissionId;
      if (submissionId != null && submissionId.isNotEmpty) {
        await _progressStore.saveAssignmentSubmission(
          assignmentId: id,
          submissionId: submissionId,
          status: model.status == AssignmentStatus.upload
              ? AssignmentStatus.submitted
              : model.status,
        );
      }
      return Success(model);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<AssignmentModel>> getSubmission(String submissionId) async {
    try {
      return Success(await _remote.getSubmission(submissionId));
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  static AssignmentModel _mergeAssignment(
    AssignmentModel assignment,
    AssignmentModel submission,
  ) {
    return AssignmentModel(
      data: assignment.data.copyWith(
        teacherNotesKey: submission.data.teacherNotesKey,
        scorePercent: submission.data.scorePercent,
        submittedAtLabel: submission.data.submittedAtLabel,
      ),
      submissionId: submission.submissionId,
      status: submission.status,
      file: submission.file ?? assignment.file,
    );
  }
}
