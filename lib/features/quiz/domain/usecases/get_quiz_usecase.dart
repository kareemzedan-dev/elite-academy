import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/quiz/domain/entities/quiz_data.dart';
import 'package:elite_academy/features/quiz/domain/repositories/quiz_repository.dart';

class GetQuizUseCase {
  GetQuizUseCase(this._repository);

  final QuizRepository _repository;

  Future<Result<QuizData>> call(String id) => _repository.getQuiz(id);
}
