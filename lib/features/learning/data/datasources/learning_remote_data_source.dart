import 'package:elite_academy/features/learning/data/models/enrollment_model.dart';
import 'package:elite_academy/features/learning/data/models/lesson_model.dart';

abstract class LearningRemoteDataSource {
  Future<List<EnrollmentModel>> getEnrollments();
  Future<EnrollmentModel> getEnrollmentDetail(String id);
  Future<LessonModel> getLesson(String id);
  Future<void> reportLessonProgress({
    required String lessonId,
    required bool isCompleted,
    int? lastPositionSeconds,
  });
  Future<List<LessonQuestionModel>> getLessonQuestions(String lessonId);
  Future<LessonQuestionModel> createLessonQuestion({
    required String lessonId,
    required String questionText,
  });
  Future<List<LessonNoteModel>> getLessonNotes(String lessonId);
  Future<LessonNoteModel> createLessonNote({
    required String lessonId,
    required String content,
  });
}
