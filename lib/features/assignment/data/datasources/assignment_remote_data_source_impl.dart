import 'package:dio/dio.dart';
import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/core/network/api_constants.dart';
import 'package:elite_academy/features/assignment/data/datasources/assignment_remote_data_source.dart';
import 'package:elite_academy/features/assignment/data/models/assignment_model.dart';

class AssignmentRemoteDataSourceImpl implements AssignmentRemoteDataSource {
  AssignmentRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<AssignmentModel> getAssignment(String id) async {
    final response =
        await _client.get(ApiConstants.studentAssignmentById(id));
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    final submission = _pickSubmission(data);
    return AssignmentModel.fromJson(data, submission: submission);
  }

  @override
  Future<AssignmentModel> submitAssignment({
    required String id,
    required FormData formData,
  }) async {
    final response = await _client.postMultipart(
      ApiConstants.studentAssignmentSubmissions(id),
      formData: formData,
    );
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    final nested = _pickSubmission(data);
    if (nested != null && data.containsKey('title')) {
      return AssignmentModel.fromJson(data, submission: nested);
    }
    if (data.containsKey('assignmentId') || data.containsKey('fileUrl')) {
      return AssignmentModel.fromJson(
        {
          '_id': id,
          'title': data['title'] ?? '',
          'description': data['description'] ?? '',
          'maxScore': data['maxScore'] ?? 100,
          'dueDate': data['dueDate'],
        },
        submission: data,
      );
    }
    return AssignmentModel.fromJson(data, submission: nested);
  }

  @override
  Future<AssignmentModel> getSubmission(String submissionId) async {
    final response = await _client
        .get(ApiConstants.studentAssignmentSubmissionById(submissionId));
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    final assignmentId =
        (data['assignmentId'] ?? data['assignment']?['_id'] ?? '').toString();
    return AssignmentModel.fromJson(
      {
        '_id': assignmentId,
        'title': data['title'] ?? '',
        'description': data['description'] ?? '',
        'maxScore': data['maxScore'] ?? 100,
      },
      submission: data,
    );
  }

  static Map<String, dynamic>? _pickSubmission(Map<String, dynamic> data) {
    const keys = [
      'latestSubmission',
      'mySubmission',
      'currentSubmission',
      'lastSubmission',
      'submission',
    ];
    for (final key in keys) {
      final latest = data[key];
      if (latest is Map) return Map<String, dynamic>.from(latest);
    }
    final list = data['submissions'];
    if (list is List && list.isNotEmpty) {
      final last = list.last;
      if (last is Map) return Map<String, dynamic>.from(last);
    }
    return null;
  }
}
