import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/learning/domain/entities/enrollment_entity.dart';
import 'package:elite_academy/features/learning/domain/entities/lesson_entity.dart';

abstract class LearningRepository {
  Future<Result<List<EnrollmentEntity>>> getEnrollments();
  Future<Result<EnrollmentEntity>> getEnrollmentDetail(String id);
  Future<Result<LessonEntity>> getLesson(String id);
  Future<Result<void>> reportLessonProgress({
    required String lessonId,
    required bool isCompleted,
    int? lastPositionSeconds,
  });
  Future<Result<List<LessonQuestionEntity>>> getLessonQuestions(String lessonId);
  Future<Result<LessonQuestionEntity>> createLessonQuestion({
    required String lessonId,
    required String questionText,
  });
  Future<Result<List<LessonNoteEntity>>> getLessonNotes(String lessonId);
  Future<Result<LessonNoteEntity>> createLessonNote({
    required String lessonId,
    required String content,
  });
}
