import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/learning/domain/entities/lesson_entity.dart';
import 'package:elite_academy/features/learning/domain/repositories/learning_repository.dart';

class GetLessonNotesUseCase {
  GetLessonNotesUseCase(this._repository);

  final LearningRepository _repository;

  Future<Result<List<LessonNoteEntity>>> call(String lessonId) {
    return _repository.getLessonNotes(lessonId);
  }
}
