import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/quiz/domain/entities/quiz_data.dart';

abstract class QuizRepository {
  Future<Result<QuizData>> getQuiz(String id);
  Future<Result<QuizAttemptEntity>> submitAttempt({
    required String quizId,
    required List<({String questionId, int selectedChoiceIndex})> answers,
  });
  Future<Result<QuizAttemptEntity>> getAttempt(String attemptId);
}
