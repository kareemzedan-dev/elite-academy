import 'package:dio/dio.dart';
import 'package:elite_academy/features/assignment/data/models/assignment_model.dart';

abstract class AssignmentRemoteDataSource {
  Future<AssignmentModel> getAssignment(String id);

  Future<AssignmentModel> submitAssignment({
    required String id,
    required FormData formData,
  });

  Future<AssignmentModel> getSubmission(String submissionId);
}
