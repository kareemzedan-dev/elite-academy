import 'package:elite_academy/features/instructor/domain/entities/instructor_analytics_entity.dart';

class InstructorAnalyticsOverviewModel extends InstructorAnalyticsOverviewEntity {
  const InstructorAnalyticsOverviewModel({
    required super.totalCourses,
    required super.publishedCourses,
    required super.totalEnrollments,
    required super.uniqueStudents,
    required super.revenueAmount,
    required super.paidOrders,
    required super.avgRating,
    required super.reviewCount,
    required super.newEnrollmentsInRange,
    required super.unansweredQuestions,
    required super.ungradedSubmissions,
  });

  factory InstructorAnalyticsOverviewModel.fromJson(Map<String, dynamic> json) {
    final totals = _asMap(json['totals']);
    final revenue = _asMap(json['revenueGenerated']);
    final rating = _asMap(json['avgRating']);
    final pending = _asMap(json['pendingWork']);
    return InstructorAnalyticsOverviewModel(
      totalCourses: _asInt(totals['totalCourses']),
      publishedCourses: _asInt(totals['publishedCourses']),
      totalEnrollments: _asInt(totals['totalEnrollments']),
      uniqueStudents: _asInt(totals['uniqueStudents']),
      revenueAmount: _asDouble(revenue['amount']),
      paidOrders: _asInt(revenue['paidOrders']),
      avgRating: _asDouble(rating['value']),
      reviewCount: _asInt(rating['reviewCount']),
      newEnrollmentsInRange: _asInt(json['newEnrollmentsInRange']),
      unansweredQuestions: _asInt(pending['unansweredQuestions']),
      ungradedSubmissions: _asInt(pending['ungradedSubmissions']),
    );
  }
}

class InstructorCourseAnalyticsRowModel extends InstructorCourseAnalyticsRow {
  const InstructorCourseAnalyticsRowModel({
    required super.courseId,
    required super.title,
    required super.status,
    required super.enrollments,
    required super.completionRatePercent,
    required super.avgRating,
    required super.ratingCount,
    required super.revenue,
  });

  factory InstructorCourseAnalyticsRowModel.fromJson(Map<String, dynamic> json) {
    return InstructorCourseAnalyticsRowModel(
      courseId: (json['courseId'] ?? json['_id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      enrollments: _asInt(json['enrollments']),
      completionRatePercent: _asDouble(json['completionRatePercent']),
      avgRating: _asDouble(json['avgRating']),
      ratingCount: _asInt(json['ratingCount']),
      revenue: _asDouble(json['revenue']),
    );
  }
}

Map<String, dynamic> _asMap(dynamic value) {
  if (value is Map) return Map<String, dynamic>.from(value);
  return const {};
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

double _asDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}
