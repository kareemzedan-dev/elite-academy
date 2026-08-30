import 'package:dio/dio.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/features/assignment/data/datasources/assignment_remote_data_source.dart';
import 'package:elite_academy/features/assignment/data/models/assignment_model.dart';
import 'package:elite_academy/features/assignment/domain/repositories/assignment_repository.dart';

class AssignmentRepositoryImpl implements AssignmentRepository {
  AssignmentRepositoryImpl({required AssignmentRemoteDataSource remote})
      : _remote = remote;

  final AssignmentRemoteDataSource _remote;

  @override
  Future<Result<AssignmentModel>> getAssignment(String id) async {
    try {
      return Success(await _remote.getAssignment(id));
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
      return Success(
        await _remote.submitAssignment(id: id, formData: formData),
      );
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
}
