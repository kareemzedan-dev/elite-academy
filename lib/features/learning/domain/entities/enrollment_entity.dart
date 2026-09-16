class EnrollmentProgressEntity {
  const EnrollmentProgressEntity({
    required this.percent,
    required this.lessonsCompletedCount,
    required this.totalLessons,
    required this.timeSpentSeconds,
    this.lastActivityAt,
  });

  final double percent;
  final int lessonsCompletedCount;
  final int totalLessons;
  final int timeSpentSeconds;
  final DateTime? lastActivityAt;
}

enum EnrollmentStatus {
  pendingPayment,
  active,
  completed;

  static EnrollmentStatus fromString(String value) {
    return switch (value) {
      'pending_payment' => EnrollmentStatus.pendingPayment,
      'active' => EnrollmentStatus.active,
      'completed' => EnrollmentStatus.completed,
      _ => EnrollmentStatus.active,
    };
  }
}

class EnrollmentCourseInfo {
  const EnrollmentCourseInfo({
    required this.id,
    required this.title,
    this.thumbnailUrl,
    this.ratingAvg = 0,
    this.ratingCount = 0,
    this.aboutDescription,
    this.lecturesCount,
    this.hoursCount,
    this.instructorId,
    this.instructorName,
    this.instructorAvatarUrl,
  });

  final String id;
  final String title;
  final String? thumbnailUrl;
  final double ratingAvg;
  final int ratingCount;
  final String? aboutDescription;
  final int? lecturesCount;
  final int? hoursCount;
  final String? instructorId;
  final String? instructorName;
  final String? instructorAvatarUrl;
}

enum CurriculumItemType { lesson, quiz, assignment }

class CurriculumItemEntity {
  const CurriculumItemEntity({
    required this.id,
    required this.title,
    required this.type,
    this.order = 0,
    this.durationMinutes,
    this.locked = false,
    this.isCompleted = false,
    this.subtitle,
    this.thumbnailUrl,
    this.videoUrl,
    this.quizId,
    this.assignmentId,
  });

  final String id;
  final String title;
  final CurriculumItemType type;
  final int order;
  final double? durationMinutes;
  final bool locked;
  final bool isCompleted;
  final String? subtitle;
  final String? thumbnailUrl;
  final String? videoUrl;
  final String? quizId;
  final String? assignmentId;
}

class CurriculumSectionEntity {
  const CurriculumSectionEntity({
    required this.id,
    required this.title,
    this.order = 0,
    this.items = const [],
  });

  final String id;
  final String title;
  final int order;
  final List<CurriculumItemEntity> items;
}

class EnrollmentEntity {
  const EnrollmentEntity({
    required this.id,
    required this.userId,
    required this.courseId,
    this.orderId,
    required this.status,
    required this.progress,
    required this.enrolledAt,
    this.completedAt,
    this.course,
    this.curriculum = const [],
  });

  final String id;
  final String userId;
  final String courseId;
  final String? orderId;
  final EnrollmentStatus status;
  final EnrollmentProgressEntity progress;
  final DateTime enrolledAt;
  final DateTime? completedAt;
  final EnrollmentCourseInfo? course;
  final List<CurriculumSectionEntity> curriculum;

  String get courseTitle => course?.title ?? '';
  String? get courseThumbnailUrl => course?.thumbnailUrl;
  double get courseRatingAvg => course?.ratingAvg ?? 0;
  int get courseRatingCount => course?.ratingCount ?? 0;
}
