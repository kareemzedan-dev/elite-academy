import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/assignment/data/models/assignment_model.dart';
import 'package:elite_academy/features/assignment/domain/repositories/assignment_repository.dart';

class GetAssignmentSubmissionUseCase {
  GetAssignmentSubmissionUseCase(this._repository);

  final AssignmentRepository _repository;

  Future<Result<AssignmentModel>> call(String submissionId) {
    return _repository.getSubmission(submissionId);
  }
}
