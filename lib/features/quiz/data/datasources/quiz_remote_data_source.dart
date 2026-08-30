import 'package:elite_academy/features/quiz/data/models/quiz_attempt_model.dart';
import 'package:elite_academy/features/quiz/data/models/quiz_model.dart';

abstract class QuizRemoteDataSource {
  Future<QuizModel> getQuiz(String id);
  Future<QuizAttemptModel> submitAttempt({
    required String quizId,
    required List<Map<String, dynamic>> answers,
  });
  Future<QuizAttemptModel> getAttempt(String attemptId);
}
