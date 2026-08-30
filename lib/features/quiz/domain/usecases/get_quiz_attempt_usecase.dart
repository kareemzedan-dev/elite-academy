import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/quiz/domain/entities/quiz_data.dart';
import 'package:elite_academy/features/quiz/domain/repositories/quiz_repository.dart';

class GetQuizAttemptUseCase {
  GetQuizAttemptUseCase(this._repository);

  final QuizRepository _repository;

  Future<Result<QuizAttemptEntity>> call(String attemptId) =>
      _repository.getAttempt(attemptId);
}
