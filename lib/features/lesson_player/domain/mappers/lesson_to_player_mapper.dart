import 'package:flutter/foundation.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/features/learning/domain/entities/lesson_entity.dart';
import 'package:elite_academy/features/lesson_player/domain/entities/lesson_player_data.dart';
import 'package:elite_academy/features/lesson_player/domain/lesson_playback_resolver.dart';
import 'package:elite_academy/features/lesson_player/domain/lesson_video_url.dart';

class LessonToPlayerMapper {
  LessonToPlayerMapper._();

  static LessonPlayerData map(LessonEntity lesson) {
    final totalSeconds = ((lesson.durationMinutes ?? 0) * 60).round();
    final rawPosition = lesson.lastPositionSeconds.clamp(0, totalSeconds > 0 ? totalSeconds : lesson.lastPositionSeconds);
    final isCompleted = lesson.isCompleted ||
        (totalSeconds > 0 && rawPosition / totalSeconds >= 0.95);
    final position = isCompleted && totalSeconds > 0 ? totalSeconds : rawPosition;
    final progress = isCompleted
        ? 1.0
        : (totalSeconds == 0 ? 0.0 : position / totalSeconds);
    final playback = resolveLessonPlayback(
      videoUrl: lesson.videoUrl,
      bunnyVideoId: lesson.bunnyVideoId,
      bunnyLibraryId: lesson.bunnyLibraryId,
      playbackToken: lesson.playbackToken,
      expires: lesson.playbackExpires,
      embedUrl: lesson.embedUrl,
    );
    debugPrint('[VideoDebug] rawUrl=${lesson.videoUrl}');
    debugPrint(
      '[VideoDebug] provider=${playback.usesBunnyPlayer ? 'bunny' : playback.usesDirectPlayer ? 'direct' : 'none'}',
    );
    debugPrint('[VideoDebug] videoId=${playback.bunny?.videoId}');
    debugPrint('[VideoDebug] libraryId=${playback.bunny?.libraryId}');
    debugPrint('[VideoDebug] embedUrl=${playback.bunny?.resolveEmbedUrl()}');
    debugPrint(
      '[VideoDebug] playerType=${playback.bunny?.preferOfficialEmbed == true ? 'official-embed' : playback.usesBunnyPlayer ? 'cdn-hls' : playback.usesDirectPlayer ? 'video_player' : 'unavailable'}',
    );
    final resolvedVideoUrl = playback.directUrl ??
        (playback.usesBunnyPlayer
            ? null
            : resolveLessonVideoUrl(lesson.videoUrl));

    return LessonPlayerData(
      lessonNumber: lesson.order > 0 ? lesson.order : 1,
      durationLabelKey: _formatDuration(totalSeconds),
      progress: progress,
      positionLabel: _formatDuration(position),
      durationTotalLabel: _formatDuration(totalSeconds),
      thumbnailAsset: resolveVideoThumbnail(
        apiThumbnail: lesson.thumbnailUrl,
        videoUrl: lesson.videoUrl,
        bunnyVideoId: lesson.bunnyVideoId,
        bunnyLibraryId: lesson.bunnyLibraryId,
        embedUrl: lesson.embedUrl,
        fallbackAsset: AssetsManager.videoThum,
      ),
      videoUrl: resolvedVideoUrl,
      playback: playback,
      locked: lesson.locked,
      quizId: lesson.quizId,
      assignmentId: lesson.assignmentId,
      aboutKey: lesson.aboutText ?? lesson.title,
      attachments: [
        for (final attachment in lesson.attachments)
          LessonAttachment(
            nameKey: attachment.fileName,
            sizeKey: attachment.fileSizeKB == null
                ? ''
                : '${attachment.fileSizeKB!.round()} KB',
            url: attachment.fileUrl,
          ),
      ],
      notes: [
        for (final note in lesson.notes) LessonToPlayerMapper.mapNote(note),
      ],
      questions: [
        for (final question in lesson.questions)
          LessonToPlayerMapper.mapQuestion(question),
      ],
    );
  }

  static LessonNote mapNote(LessonNoteEntity note) {
    return LessonNote(
      id: note.id,
      bodyText: note.content,
      timeKey: _formatDateTime(note.createdAt),
    );
  }

  static LessonQuestion mapQuestion(LessonQuestionEntity question) {
    final name = (question.authorName?.trim().isNotEmpty ?? false)
        ? question.authorName!.trim()
        : 'Student';
    return LessonQuestion(
      id: question.id,
      userName: name,
      timeLabel: _formatDateTime(question.createdAt),
      questionText: question.questionText,
      answerText: question.answerText?.trim() ?? '',
      avatarUrl: question.authorAvatarUrl,
    );
  }

  /// Local display: `dd/MM/yyyy - HH:mm` (matches notifications style).
  static String _formatDateTime(DateTime? value) {
    if (value == null) return '';
    final local = value.toLocal();
    final d = local.day.toString().padLeft(2, '0');
    final m = local.month.toString().padLeft(2, '0');
    final y = local.year.toString();
    final h = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    return '$d/$m/$y - $h:$min';
  }

  static String _formatDuration(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}
