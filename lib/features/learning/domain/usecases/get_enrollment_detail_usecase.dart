import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/learning/domain/entities/enrollment_entity.dart';
import 'package:elite_academy/features/learning/domain/repositories/learning_repository.dart';

class GetEnrollmentDetailUseCase {
  GetEnrollmentDetailUseCase(this._repository);

  final LearningRepository _repository;

  Future<Result<EnrollmentEntity>> call(String id) =>
      _repository.getEnrollmentDetail(id);
}
