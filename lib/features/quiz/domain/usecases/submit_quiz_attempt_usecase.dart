import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/quiz/domain/entities/quiz_data.dart';
import 'package:elite_academy/features/quiz/domain/repositories/quiz_repository.dart';

class SubmitQuizAttemptUseCase {
  SubmitQuizAttemptUseCase(this._repository);

  final QuizRepository _repository;

  Future<Result<QuizAttemptEntity>> call({
    required String quizId,
    required List<({String questionId, int selectedChoiceIndex})> answers,
  }) {
    return _repository.submitAttempt(quizId: quizId, answers: answers);
  }
}
