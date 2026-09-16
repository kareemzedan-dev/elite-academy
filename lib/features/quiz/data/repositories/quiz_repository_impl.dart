import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/core/storage/assessment_progress_store.dart';
import 'package:elite_academy/features/quiz/data/datasources/quiz_remote_data_source.dart';
import 'package:elite_academy/features/quiz/domain/entities/quiz_data.dart';
import 'package:elite_academy/features/quiz/domain/repositories/quiz_repository.dart';

class QuizRepositoryImpl implements QuizRepository {
  QuizRepositoryImpl({
    required QuizRemoteDataSource remote,
    required AssessmentProgressStore progressStore,
  })  : _remote = remote,
        _progressStore = progressStore;

  final QuizRemoteDataSource _remote;
  final AssessmentProgressStore _progressStore;

  @override
  Future<Result<QuizData>> getQuiz(String id) async {
    try {
      final quiz = await _remote.getQuiz(id);
      final nested = quiz.lastAttempt;
      if (nested != null && nested.id.isNotEmpty) {
        await _progressStore.saveQuizAttempt(
          quizId: id,
          attemptId: nested.id,
          passed: nested.passed,
        );
        return Success(quiz);
      }

      final savedId = await _progressStore.quizAttemptId(id);
      if (savedId == null) return Success(quiz);

      try {
        final attempt = await _remote.getAttempt(savedId);
        await _progressStore.saveQuizAttempt(
          quizId: id,
          attemptId: attempt.id,
          passed: attempt.passed,
        );
        return Success(quiz.copyWith(lastAttempt: attempt));
      } on ApiException catch (e) {
        if (e.failure is NotFoundFailure) {
          await _progressStore.clearQuiz(id);
        }
        return Success(quiz);
      } catch (_) {
        return Success(quiz);
      }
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
      await _progressStore.saveQuizAttempt(
        quizId: quizId,
        attemptId: attempt.id,
        passed: attempt.passed,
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
