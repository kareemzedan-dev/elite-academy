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
    this.scorePercent = 0,
    this.submittedAtLabel,
  });

  final String sectionTitleKey;
  final String titleKey;
  final String bodyKey;
  final String deadline;
  final int maxPoints;
  final String courseTitleKey;
  final String? teacherNotesKey;
  final int scorePercent;
  final String? submittedAtLabel;

  AssignmentData copyWith({
    String? sectionTitleKey,
    String? titleKey,
    String? bodyKey,
    String? deadline,
    int? maxPoints,
    String? courseTitleKey,
    String? teacherNotesKey,
    int? scorePercent,
    String? submittedAtLabel,
  }) {
    return AssignmentData(
      sectionTitleKey: sectionTitleKey ?? this.sectionTitleKey,
      titleKey: titleKey ?? this.titleKey,
      bodyKey: bodyKey ?? this.bodyKey,
      deadline: deadline ?? this.deadline,
      maxPoints: maxPoints ?? this.maxPoints,
      courseTitleKey: courseTitleKey ?? this.courseTitleKey,
      teacherNotesKey: teacherNotesKey ?? this.teacherNotesKey,
      scorePercent: scorePercent ?? this.scorePercent,
      submittedAtLabel: submittedAtLabel ?? this.submittedAtLabel,
    );
  }
}
