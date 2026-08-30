import 'package:elite_academy/features/instructor/data/models/instructor_analytics_model.dart';

abstract class InstructorRemoteDataSource {
  Future<InstructorAnalyticsOverviewModel> getAnalyticsOverview({
    String? from,
    String? to,
  });

  Future<List<InstructorCourseAnalyticsRowModel>> getAnalyticsCourses({
    String? from,
    String? to,
  });
}
