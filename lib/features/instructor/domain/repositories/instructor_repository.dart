import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/instructor/domain/entities/instructor_analytics_entity.dart';

abstract class InstructorRepository {
  Future<Result<InstructorAnalyticsBundle>> getAnalytics({
    String? from,
    String? to,
  });
}
