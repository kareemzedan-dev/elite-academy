class ContinueCourse {
  const ContinueCourse({
    required this.enrollmentId,
    required this.courseId,
    required this.titleKey,
    required this.instructorKey,
    required this.imageAsset,
    required this.progress,
    required this.completedLectures,
    required this.totalLectures,
  });

  /// Backend enrollment `_id` — use this to open Course Home.
  final String enrollmentId;
  final String courseId;
  final String titleKey;
  final String instructorKey;
  final String imageAsset;
  final double progress;
  final int completedLectures;
  final int totalLectures;
}
