import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/learning/domain/entities/enrollment_entity.dart';
import 'package:elite_academy/features/learning/domain/repositories/learning_repository.dart';

class GetEnrollmentsUseCase {
  GetEnrollmentsUseCase(this._repository);

  final LearningRepository _repository;

  Future<Result<List<EnrollmentEntity>>> call() => _repository.getEnrollments();
}
