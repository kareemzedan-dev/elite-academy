import 'package:dio/dio.dart';
import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/assignment/data/models/assignment_model.dart';

abstract class AssignmentRepository {
  Future<Result<AssignmentModel>> getAssignment(String id);

  Future<Result<AssignmentModel>> submitAssignment({
    required String id,
    required FormData formData,
  });

  Future<Result<AssignmentModel>> getSubmission(String submissionId);
}
