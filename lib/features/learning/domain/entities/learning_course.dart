enum LearningFilter {
  all,
  inProgress,
  completed;

  String get labelKey => switch (this) {
        LearningFilter.all => 'learning_filter_all',
        LearningFilter.inProgress => 'learning_filter_in_progress',
        LearningFilter.completed => 'learning_filter_completed',
      };
}

enum LearningCourseStatus { inProgress, completed }

class LearningCourse {
  const LearningCourse({
    required this.enrollmentId,
    required this.courseId,
    required this.titleKey,
    required this.imageAsset,
    required this.rating,
    required this.maxRating,
    required this.lecturesCount,
    required this.progress,
    required this.status,
    this.isFavorite = false,
  });

  /// Backend enrollment `_id` — required to open Course Home / detail.
  final String enrollmentId;

  /// Backend course `_id` — used for favorites and course-scoped APIs.
  final String courseId;

  final String titleKey;
  final String imageAsset;
  final double rating;
  final double maxRating;
  final int lecturesCount;
  final double progress;
  final LearningCourseStatus status;
  final bool isFavorite;

  bool get isCompleted => status == LearningCourseStatus.completed;

  /// Prefer enrollment id for seeds/keys; fall back to course id.
  String get id =>
      enrollmentId.isNotEmpty ? enrollmentId : courseId;
}
