class ContinueCourse {
  const ContinueCourse({
    required this.titleKey,
    required this.instructorKey,
    required this.imageAsset,
    required this.progress,
    required this.completedLectures,
    required this.totalLectures,
  });

  final String titleKey;
  final String instructorKey;
  final String imageAsset;
  final double progress;
  final int completedLectures;
  final int totalLectures;
}
