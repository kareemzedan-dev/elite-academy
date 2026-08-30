import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/learning/domain/entities/lesson_entity.dart';
import 'package:elite_academy/features/learning/domain/repositories/learning_repository.dart';

class GetLessonQuestionsUseCase {
  GetLessonQuestionsUseCase(this._repository);

  final LearningRepository _repository;

  Future<Result<List<LessonQuestionEntity>>> call(String lessonId) {
    return _repository.getLessonQuestions(lessonId);
  }
}
