import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/learning/domain/entities/lesson_entity.dart';
import 'package:elite_academy/features/learning/domain/repositories/learning_repository.dart';

class CreateLessonQuestionUseCase {
  CreateLessonQuestionUseCase(this._repository);

  final LearningRepository _repository;

  /// Body contract: `{ questionText: string, max 1000 chars }`
  /// `POST /student/lessons/:id/questions`
  Future<Result<LessonQuestionEntity>> call({
    required String lessonId,
    required String questionText,
  }) {
    return _repository.createLessonQuestion(
      lessonId: lessonId,
      questionText: questionText,
    );
  }
}
