import 'package:dio/dio.dart';
import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/assignment/data/models/assignment_model.dart';
import 'package:elite_academy/features/assignment/domain/repositories/assignment_repository.dart';

class SubmitAssignmentUseCase {
  SubmitAssignmentUseCase(this._repository);

  final AssignmentRepository _repository;

  Future<Result<AssignmentModel>> call({
    required String id,
    required FormData formData,
  }) {
    return _repository.submitAssignment(id: id, formData: formData);
  }
}
