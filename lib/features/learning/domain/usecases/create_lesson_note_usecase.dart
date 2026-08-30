import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/learning/domain/entities/lesson_entity.dart';
import 'package:elite_academy/features/learning/domain/repositories/learning_repository.dart';

class CreateLessonNoteUseCase {
  CreateLessonNoteUseCase(this._repository);

  final LearningRepository _repository;

  /// Body contract: `{ content: string, max 1000 chars }`
  /// `POST /student/lessons/:id/notes`
  Future<Result<LessonNoteEntity>> call({
    required String lessonId,
    required String content,
  }) {
    return _repository.createLessonNote(
      lessonId: lessonId,
      content: content,
    );
  }
}
