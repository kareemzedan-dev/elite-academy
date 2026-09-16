enum CourseHomeTab { content, about }

enum CourseHomeItemType { lesson, quiz, assignment }

enum CourseHomeItemState { completed, active, locked }

class CourseHomeItem {
  const CourseHomeItem({
    required this.id,
    required this.titleKey,
    required this.subtitleKey,
    required this.type,
    required this.state,
    this.durationMinutes,
    this.quizId,
    this.assignmentId,
  });

  final String id;
  final String titleKey;
  final String subtitleKey;
  final CourseHomeItemType type;
  final CourseHomeItemState state;
  final int? durationMinutes;
  final String? quizId;
  final String? assignmentId;
}

class CourseHomeSection {
  const CourseHomeSection({
    required this.id,
    required this.titleKey,
    required this.subtitleKey,
    required this.items,
  });

  final String id;
  final String titleKey;
  final String subtitleKey;
  final List<CourseHomeItem> items;
}

enum CourseHomeStatKind { completedLessons, timeSpent, lastActivity }

class CourseHomeStat {
  const CourseHomeStat({
    required this.kind,
    required this.labelKey,
    required this.valueKey,
  });

  final CourseHomeStatKind kind;
  final String labelKey;
  final String valueKey;
}

class CourseHomeData {
  const CourseHomeData({
    required this.titleKey,
    required this.imageAsset,
    required this.progress,
    required this.completedLessons,
    required this.totalLessons,
    required this.aboutKey,
    required this.rating,
    required this.userRating,
    required this.lecturesCount,
    required this.hoursCount,
    required this.stats,
    required this.sections,
    this.courseId,
    this.instructorId,
    this.instructorName,
    this.instructorAvatarUrl,
    this.isCompleted = false,
  });

  final String titleKey;
  final String imageAsset;
  final double progress;
  final int completedLessons;
  final int totalLessons;
  final String aboutKey;
  final double rating;
  final double userRating;
  final int lecturesCount;
  final int hoursCount;
  final List<CourseHomeStat> stats;
  final List<CourseHomeSection> sections;
  final String? courseId;
  final String? instructorId;
  final String? instructorName;
  final String? instructorAvatarUrl;
  final bool isCompleted;
}
