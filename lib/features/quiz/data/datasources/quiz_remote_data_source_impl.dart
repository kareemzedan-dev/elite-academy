import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/core/network/api_constants.dart';
import 'package:elite_academy/features/quiz/data/datasources/quiz_remote_data_source.dart';
import 'package:elite_academy/features/quiz/data/models/quiz_attempt_model.dart';
import 'package:elite_academy/features/quiz/data/models/quiz_model.dart';

class QuizRemoteDataSourceImpl implements QuizRemoteDataSource {
  QuizRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<QuizModel> getQuiz(String id) async {
    final response = await _client.get(ApiConstants.studentQuizById(id));
    final data = ApiClient.dataAsMap(response);
    if (data == null) {
      throw Exception('Invalid quiz response');
    }
    return QuizModel.fromJson(data);
  }

  @override
  Future<QuizAttemptModel> submitAttempt({
    required String quizId,
    required List<Map<String, dynamic>> answers,
  }) async {
    final response = await _client.post(
      ApiConstants.studentQuizAttempts(quizId),
      data: {'answers': answers},
    );
    final data = ApiClient.dataAsMap(response);
    if (data == null) {
      throw Exception('Invalid quiz attempt response');
    }
    return QuizAttemptModel.fromJson(data);
  }

  @override
  Future<QuizAttemptModel> getAttempt(String attemptId) async {
    final response =
        await _client.get(ApiConstants.studentQuizAttemptById(attemptId));
    final data = ApiClient.dataAsMap(response);
    if (data == null) {
      throw Exception('Invalid quiz attempt response');
    }
    return QuizAttemptModel.fromJson(data);
  }
}
