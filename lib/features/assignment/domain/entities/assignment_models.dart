class AssignmentFile {
  const AssignmentFile({
    required this.name,
    this.path,
  });

  final String name;
  final String? path;
}

enum AssignmentStatus { upload, submitted, graded }

class AssignmentData {
  const AssignmentData({
    required this.sectionTitleKey,
    required this.titleKey,
    required this.bodyKey,
    required this.deadline,
    required this.maxPoints,
    required this.courseTitleKey,
    this.teacherNotesKey,
    this.scorePercent = 80,
    this.passingPercent = 70,
  });

  final String sectionTitleKey;
  final String titleKey;
  final String bodyKey;
  final String deadline;
  final int maxPoints;
  final String courseTitleKey;
  final String? teacherNotesKey;
  final int scorePercent;
  final int passingPercent;
}
