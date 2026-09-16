import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/features/learning/data/datasources/learning_remote_data_source.dart';
import 'package:elite_academy/features/learning/domain/entities/enrollment_entity.dart';
import 'package:elite_academy/features/learning/domain/entities/lesson_entity.dart';
import 'package:elite_academy/features/learning/domain/repositories/learning_repository.dart';

class LearningRepositoryImpl implements LearningRepository {
  LearningRepositoryImpl({required LearningRemoteDataSource remote})
      : _remote = remote;

  final LearningRemoteDataSource _remote;
  List<EnrollmentEntity>? _enrollmentsCache;
  DateTime? _enrollmentsCachedAt;
  static const _enrollmentsTtl = Duration(seconds: 8);

  void invalidateEnrollmentsCache() {
    _enrollmentsCache = null;
    _enrollmentsCachedAt = null;
  }

  @override
  Future<Result<List<EnrollmentEntity>>> getEnrollments() async {
    final cached = _enrollmentsCache;
    final cachedAt = _enrollmentsCachedAt;
    if (cached != null &&
        cachedAt != null &&
        DateTime.now().difference(cachedAt) < _enrollmentsTtl) {
      return Success(cached);
    }
    try {
      final enrollments = await _remote.getEnrollments();
      _enrollmentsCache = enrollments;
      _enrollmentsCachedAt = DateTime.now();
      return Success(enrollments);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<EnrollmentEntity>> getEnrollmentDetail(String id) async {
    try {
      final enrollment = await _remote.getEnrollmentDetail(id);
      return Success(enrollment);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<LessonEntity>> getLesson(String id) async {
    try {
      final lesson = await _remote.getLesson(id);
      return Success(lesson);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<void>> reportLessonProgress({
    required String lessonId,
    required bool isCompleted,
    int? lastPositionSeconds,
  }) async {
    try {
      await _remote.reportLessonProgress(
        lessonId: lessonId,
        isCompleted: isCompleted,
        lastPositionSeconds: lastPositionSeconds,
      );
      invalidateEnrollmentsCache();
      return const Success(null);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<List<LessonQuestionEntity>>> getLessonQuestions(
    String lessonId,
  ) async {
    try {
      final questions = await _remote.getLessonQuestions(lessonId);
      return Success(questions);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<LessonQuestionEntity>> createLessonQuestion({
    required String lessonId,
    required String questionText,
  }) async {
    try {
      final question = await _remote.createLessonQuestion(
        lessonId: lessonId,
        questionText: questionText,
      );
      return Success(question);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<List<LessonNoteEntity>>> getLessonNotes(String lessonId) async {
    try {
      final notes = await _remote.getLessonNotes(lessonId);
      return Success(notes);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<LessonNoteEntity>> createLessonNote({
    required String lessonId,
    required String content,
  }) async {
    try {
      final note = await _remote.createLessonNote(
        lessonId: lessonId,
        content: content,
      );
      return Success(note);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }
}
