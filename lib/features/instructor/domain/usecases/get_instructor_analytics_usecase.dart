import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/instructor/domain/entities/instructor_analytics_entity.dart';
import 'package:elite_academy/features/instructor/domain/repositories/instructor_repository.dart';

class GetInstructorAnalyticsUseCase {
  GetInstructorAnalyticsUseCase(this._repository);

  final InstructorRepository _repository;

  Future<Result<InstructorAnalyticsBundle>> call({
    String? from,
    String? to,
  }) {
    return _repository.getAnalytics(from: from, to: to);
  }
}
