import 'package:elite_academy/core/utils/mongo_id.dart';
import 'package:elite_academy/features/learning/domain/entities/enrollment_entity.dart';

enum CoursePurchaseCta {
  buy,
  continueLearning,
  completed,
}

class CourseEnrollmentMatch {
  const CourseEnrollmentMatch({
    required this.enrollmentId,
    required this.courseId,
    required this.status,
  });

  final String enrollmentId;
  final String courseId;
  final EnrollmentStatus status;

  bool get isCompleted => status == EnrollmentStatus.completed;

  CoursePurchaseCta get cta => isCompleted
      ? CoursePurchaseCta.completed
      : CoursePurchaseCta.continueLearning;

  String get debugCtaLabel => switch (cta) {
        CoursePurchaseCta.completed => 'Completed',
        CoursePurchaseCta.continueLearning => 'Continue Learning',
        CoursePurchaseCta.buy => 'Buy',
      };
}

/// Indexes paid enrollments by course id for catalog/home cards.
class CourseEnrollmentLookup {
  CourseEnrollmentLookup._(this._byCourseId);

  factory CourseEnrollmentLookup.empty() =>
      CourseEnrollmentLookup._(const {});

  factory CourseEnrollmentLookup.fromEnrollments(
    List<EnrollmentEntity> enrollments,
  ) {
    final byCourseId = <String, CourseEnrollmentMatch>{};
    for (final enrollment in enrollments) {
      if (enrollment.id.isEmpty) continue;
      if (enrollment.status == EnrollmentStatus.pendingPayment) continue;

      final match = CourseEnrollmentMatch(
        enrollmentId: enrollment.id,
        courseId: extractMongoId(enrollment.courseId),
        status: enrollment.status,
      );
      _index(byCourseId, enrollment.courseId, match);
      _index(byCourseId, enrollment.course?.id, match);
    }
    return CourseEnrollmentLookup._(byCourseId);
  }

  final Map<String, CourseEnrollmentMatch> _byCourseId;

  CourseEnrollmentMatch? find(String? courseId) {
    final id = extractMongoId(courseId);
    if (id.isEmpty) return null;
    return _byCourseId[id];
  }

  static void _index(
    Map<String, CourseEnrollmentMatch> map,
    String? rawId,
    CourseEnrollmentMatch match,
  ) {
    final id = extractMongoId(rawId);
    if (id.isEmpty) return;
    final existing = map[id];
    if (existing == null ||
        (!existing.isCompleted && match.isCompleted)) {
      map[id] = match;
    }
  }
}
