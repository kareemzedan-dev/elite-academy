import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/core/network/api_constants.dart';
import 'package:elite_academy/features/instructor/data/datasources/instructor_remote_data_source.dart';
import 'package:elite_academy/features/instructor/data/models/instructor_analytics_model.dart';

class InstructorRemoteDataSourceImpl implements InstructorRemoteDataSource {
  InstructorRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  Map<String, dynamic> _rangeParams({String? from, String? to}) => {
        if (from != null && from.isNotEmpty) 'from': from,
        if (to != null && to.isNotEmpty) 'to': to,
      };

  @override
  Future<InstructorAnalyticsOverviewModel> getAnalyticsOverview({
    String? from,
    String? to,
  }) async {
    final response = await _client.get(
      ApiConstants.instructorAnalyticsOverview,
      queryParameters: _rangeParams(from: from, to: to),
    );
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    return InstructorAnalyticsOverviewModel.fromJson(data);
  }

  @override
  Future<List<InstructorCourseAnalyticsRowModel>> getAnalyticsCourses({
    String? from,
    String? to,
  }) async {
    final response = await _client.get(
      ApiConstants.instructorAnalyticsCourses,
      queryParameters: _rangeParams(from: from, to: to),
    );
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    final courses = data['courses'];
    if (courses is! List) return const [];
    return courses
        .whereType<Map>()
        .map(
          (e) => InstructorCourseAnalyticsRowModel.fromJson(
            Map<String, dynamic>.from(e),
          ),
        )
        .toList();
  }
}
