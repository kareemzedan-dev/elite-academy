class LessonAttachmentEntity {
  const LessonAttachmentEntity({
    required this.id,
    required this.fileName,
    this.fileUrl,
    this.fileSizeKB,
  });

  final String id;
  final String fileName;
  final String? fileUrl;
  final double? fileSizeKB;
}

class LessonNoteEntity {
  const LessonNoteEntity({
    required this.id,
    required this.content,
    this.createdAt,
  });

  final String id;
  final String content;
  final DateTime? createdAt;
}

class LessonQuestionEntity {
  const LessonQuestionEntity({
    required this.id,
    required this.questionText,
    this.answerText,
    this.authorName,
    this.authorAvatarUrl,
    this.createdAt,
  });

  final String id;
  final String questionText;
  final String? answerText;

  /// From populated `userId.fullName` on list responses.
  final String? authorName;

  /// From populated `userId.avatarUrl` when the API includes it.
  final String? authorAvatarUrl;
  final DateTime? createdAt;
}

class LessonEntity {
  const LessonEntity({
    required this.id,
    required this.title,
    this.order = 0,
    this.durationMinutes,
    this.videoUrl,
    this.bunnyVideoId,
    this.bunnyLibraryId,
    this.playbackToken,
    this.playbackExpires,
    this.embedUrl,
    this.thumbnailUrl,
    this.aboutText,
    this.locked = false,
    this.isCompleted = false,
    this.lastPositionSeconds = 0,
    this.attachments = const [],
    this.notes = const [],
    this.questions = const [],
    this.quizId,
    this.assignmentId,
  });

  final String id;
  final String title;
  final int order;
  final double? durationMinutes;
  final String? videoUrl;

  /// Bunny Stream video GUID (preferred over parsing [videoUrl]).
  final String? bunnyVideoId;

  /// Bunny Stream library id (public; not a secret).
  final int? bunnyLibraryId;

  /// Backend-minted embed view token for protected playback.
  final String? playbackToken;

  /// Unix seconds expiration for [playbackToken].
  final int? playbackExpires;

  /// Optional fully signed Bunny iframe embed URL from backend.
  final String? embedUrl;

  /// Lesson / video poster from the API when provided.
  final String? thumbnailUrl;

  final String? aboutText;
  final bool locked;
  final bool isCompleted;
  final int lastPositionSeconds;
  final List<LessonAttachmentEntity> attachments;
  final List<LessonNoteEntity> notes;
  final List<LessonQuestionEntity> questions;

  /// Production read-model pointer; not a lesson child FK.
  final String? quizId;

  /// Production read-model pointer; parent is the section, not this lesson.
  final String? assignmentId;
}
