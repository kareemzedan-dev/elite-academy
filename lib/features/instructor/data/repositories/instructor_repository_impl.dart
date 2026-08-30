import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/features/instructor/data/datasources/instructor_remote_data_source.dart';
import 'package:elite_academy/features/instructor/domain/entities/instructor_analytics_entity.dart';
import 'package:elite_academy/features/instructor/domain/repositories/instructor_repository.dart';

class InstructorRepositoryImpl implements InstructorRepository {
  InstructorRepositoryImpl({required InstructorRemoteDataSource remote})
      : _remote = remote;

  final InstructorRemoteDataSource _remote;

  @override
  Future<Result<InstructorAnalyticsBundle>> getAnalytics({
    String? from,
    String? to,
  }) async {
    try {
      final overview = await _remote.getAnalyticsOverview(from: from, to: to);
      final courses = await _remote.getAnalyticsCourses(from: from, to: to);
      return Success(
        InstructorAnalyticsBundle(overview: overview, courses: courses),
      );
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }
}
