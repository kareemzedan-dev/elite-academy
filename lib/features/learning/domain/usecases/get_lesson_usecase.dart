import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/learning/domain/entities/lesson_entity.dart';
import 'package:elite_academy/features/learning/domain/repositories/learning_repository.dart';

class GetLessonUseCase {
  GetLessonUseCase(this._repository);

  final LearningRepository _repository;

  Future<Result<LessonEntity>> call(String id) => _repository.getLesson(id);
}
