import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/features/quiz/data/datasources/quiz_remote_data_source.dart';
import 'package:elite_academy/features/quiz/domain/entities/quiz_data.dart';
import 'package:elite_academy/features/quiz/domain/repositories/quiz_repository.dart';

class QuizRepositoryImpl implements QuizRepository {
  QuizRepositoryImpl({required QuizRemoteDataSource remote}) : _remote = remote;

  final QuizRemoteDataSource _remote;

  @override
  Future<Result<QuizData>> getQuiz(String id) async {
    try {
      final quiz = await _remote.getQuiz(id);
      return Success(quiz);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<QuizAttemptEntity>> submitAttempt({
    required String quizId,
    required List<({String questionId, int selectedChoiceIndex})> answers,
  }) async {
    try {
      final attempt = await _remote.submitAttempt(
        quizId: quizId,
        answers: [
          for (final answer in answers)
            {
              'questionId': answer.questionId,
              'selectedChoiceIndex': answer.selectedChoiceIndex,
            },
        ],
      );
      return Success(attempt);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<QuizAttemptEntity>> getAttempt(String attemptId) async {
    try {
      final attempt = await _remote.getAttempt(attemptId);
      return Success(attempt);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }
}
