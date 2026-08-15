enum LessonPlayerTab { about, attachments, notes, qa }

class LessonAttachment {
  const LessonAttachment({
    required this.nameKey,
    required this.sizeKey,
  });

  final String nameKey;
  final String sizeKey;
}

class LessonNote {
  const LessonNote({
    required this.id,
    this.bodyKey,
    this.bodyText,
    required this.timeKey,
  }) : assert(bodyKey != null || bodyText != null);

  final String id;
  final String? bodyKey;
  final String? bodyText;
  final String timeKey;
}

class LessonQuestion {
  const LessonQuestion({
    required this.id,
    required this.userNameKey,
    required this.timeKey,
    required this.questionKey,
    required this.answerKey,
    required this.avatarAsset,
  });

  final String id;
  final String userNameKey;
  final String timeKey;
  final String questionKey;
  final String answerKey;
  final String avatarAsset;
}

class LessonPlayerData {
  const LessonPlayerData({
    required this.lessonNumber,
    required this.durationLabelKey,
    required this.progress,
    required this.positionLabel,
    required this.durationTotalLabel,
    required this.thumbnailAsset,
    required this.aboutKey,
    required this.attachments,
    required this.notes,
    required this.questions,
  });

  final int lessonNumber;
  final String durationLabelKey;
  final double progress;
  final String positionLabel;
  final String durationTotalLabel;
  final String thumbnailAsset;
  final String aboutKey;
  final List<LessonAttachment> attachments;
  final List<LessonNote> notes;
  final List<LessonQuestion> questions;
}
