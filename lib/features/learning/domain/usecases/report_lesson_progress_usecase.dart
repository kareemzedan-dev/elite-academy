import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/learning/domain/repositories/learning_repository.dart';

class ReportLessonProgressUseCase {
  ReportLessonProgressUseCase(this._repository);

  final LearningRepository _repository;

  Future<Result<void>> call({
    required String lessonId,
    required bool isCompleted,
    int? lastPositionSeconds,
  }) {
    return _repository.reportLessonProgress(
      lessonId: lessonId,
      isCompleted: isCompleted,
      lastPositionSeconds: lastPositionSeconds,
    );
  }
}
