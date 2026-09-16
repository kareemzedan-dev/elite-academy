import 'package:elite_academy/features/lesson_player/domain/entities/lesson_playback_source.dart';

enum LessonPlayerTab { about, attachments, notes, qa }

class LessonAttachment {
  const LessonAttachment({
    required this.nameKey,
    required this.sizeKey,
    this.url,
  });

  final String nameKey;
  final String sizeKey;
  final String? url;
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
    required this.userName,
    required this.timeLabel,
    required this.questionText,
    required this.answerText,
    this.avatarUrl,
  });

  final String id;
  final String userName;
  final String timeLabel;
  final String questionText;
  final String answerText;
  final String? avatarUrl;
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
    this.videoUrl,
    this.playback = const LessonPlaybackSource(),
    this.locked = false,
    this.quizId,
    this.assignmentId,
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

  /// Legacy resolved URL (kept for callers that still read it).
  final String? videoUrl;

  /// Preferred playback descriptor (Bunny embed vs direct URL).
  final LessonPlaybackSource playback;

  final bool locked;
  final String? quizId;
  final String? assignmentId;

  LessonPlayerData copyWith({
    int? lessonNumber,
    String? durationLabelKey,
    double? progress,
    String? positionLabel,
    String? durationTotalLabel,
    String? thumbnailAsset,
    String? aboutKey,
    List<LessonAttachment>? attachments,
    List<LessonNote>? notes,
    List<LessonQuestion>? questions,
    String? videoUrl,
    LessonPlaybackSource? playback,
    bool? locked,
    String? quizId,
    String? assignmentId,
    bool clearQuizId = false,
    bool clearAssignmentId = false,
  }) {
    return LessonPlayerData(
      lessonNumber: lessonNumber ?? this.lessonNumber,
      durationLabelKey: durationLabelKey ?? this.durationLabelKey,
      progress: progress ?? this.progress,
      positionLabel: positionLabel ?? this.positionLabel,
      durationTotalLabel: durationTotalLabel ?? this.durationTotalLabel,
      thumbnailAsset: thumbnailAsset ?? this.thumbnailAsset,
      aboutKey: aboutKey ?? this.aboutKey,
      attachments: attachments ?? this.attachments,
      notes: notes ?? this.notes,
      questions: questions ?? this.questions,
      videoUrl: videoUrl ?? this.videoUrl,
      playback: playback ?? this.playback,
      locked: locked ?? this.locked,
      quizId: clearQuizId ? null : (quizId ?? this.quizId),
      assignmentId:
          clearAssignmentId ? null : (assignmentId ?? this.assignmentId),
    );
  }
}
