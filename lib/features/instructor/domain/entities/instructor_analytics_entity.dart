/// Instructor analytics overview from GET /instructor/analytics/overview.
class InstructorAnalyticsOverviewEntity {
  const InstructorAnalyticsOverviewEntity({
    required this.totalCourses,
    required this.publishedCourses,
    required this.totalEnrollments,
    required this.uniqueStudents,
    required this.revenueAmount,
    required this.paidOrders,
    required this.avgRating,
    required this.reviewCount,
    required this.newEnrollmentsInRange,
    required this.unansweredQuestions,
    required this.ungradedSubmissions,
  });

  final int totalCourses;
  final int publishedCourses;
  final int totalEnrollments;
  final int uniqueStudents;
  final double revenueAmount;
  final int paidOrders;
  final double avgRating;
  final int reviewCount;
  final int newEnrollmentsInRange;
  final int unansweredQuestions;
  final int ungradedSubmissions;
}

class InstructorCourseAnalyticsRow {
  const InstructorCourseAnalyticsRow({
    required this.courseId,
    required this.title,
    required this.status,
    required this.enrollments,
    required this.completionRatePercent,
    required this.avgRating,
    required this.ratingCount,
    required this.revenue,
  });

  final String courseId;
  final String title;
  final String status;
  final int enrollments;
  final double completionRatePercent;
  final double avgRating;
  final int ratingCount;
  final double revenue;
}

class InstructorAnalyticsBundle {
  const InstructorAnalyticsBundle({
    required this.overview,
    required this.courses,
  });

  final InstructorAnalyticsOverviewEntity overview;
  final List<InstructorCourseAnalyticsRow> courses;
}
