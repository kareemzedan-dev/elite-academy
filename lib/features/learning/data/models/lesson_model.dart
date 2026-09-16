import 'package:elite_academy/features/learning/domain/entities/lesson_entity.dart';
import 'package:elite_academy/features/lesson_player/domain/lesson_playback_resolver.dart';

class LessonAttachmentModel extends LessonAttachmentEntity {
  const LessonAttachmentModel({
    required super.id,
    required super.fileName,
    super.fileUrl,
    super.fileSizeKB,
  });

  factory LessonAttachmentModel.fromJson(Map<String, dynamic> json) {
    return LessonAttachmentModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      fileName: (json['fileName'] ?? json['name'] ?? '').toString(),
      fileUrl: json['fileUrl']?.toString(),
      fileSizeKB: _asDoubleOrNull(json['fileSizeKB']),
    );
  }
}

class LessonNoteModel extends LessonNoteEntity {
  const LessonNoteModel({
    required super.id,
    required super.content,
    super.createdAt,
  });

  factory LessonNoteModel.fromJson(Map<String, dynamic> json) {
    return LessonNoteModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      content: (json['content'] ?? '').toString(),
      createdAt: _parseDateTime(json['createdAt']),
    );
  }
}

class LessonQuestionModel extends LessonQuestionEntity {
  const LessonQuestionModel({
    required super.id,
    required super.questionText,
    super.answerText,
    super.authorName,
    super.authorAvatarUrl,
    super.createdAt,
  });

  factory LessonQuestionModel.fromJson(Map<String, dynamic> json) {
    final answer = json['answer'];
    String? answerText;
    if (answer is Map) {
      answerText = answer['text']?.toString();
      if (answerText != null && answerText.trim().isEmpty) {
        answerText = null;
      }
    } else if (answer is String) {
      answerText = answer;
    }

    final userId = json['userId'];
    return LessonQuestionModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      questionText: (json['questionText'] ?? json['text'] ?? '').toString(),
      answerText: answerText,
      authorName: _extractAuthorName(userId),
      authorAvatarUrl: _extractAuthorAvatar(userId),
      createdAt: _parseDateTime(json['createdAt']),
    );
  }

  static String? _extractAuthorName(dynamic userId) {
    if (userId is Map) {
      final name =
          (userId['fullName'] ?? userId['name'] ?? '').toString().trim();
      return name.isEmpty ? null : name;
    }
    return null;
  }

  static String? _extractAuthorAvatar(dynamic userId) {
    if (userId is Map) {
      final url = userId['avatarUrl']?.toString().trim();
      if (url == null || url.isEmpty || url.toLowerCase() == 'null') {
        return null;
      }
      return url;
    }
    return null;
  }
}

class LessonModel extends LessonEntity {
  const LessonModel({
    required super.id,
    required super.title,
    super.order,
    super.durationMinutes,
    super.videoUrl,
    super.bunnyVideoId,
    super.bunnyLibraryId,
    super.playbackToken,
    super.playbackExpires,
    super.embedUrl,
    super.thumbnailUrl,
    super.aboutText,
    super.locked,
    super.isCompleted,
    super.lastPositionSeconds,
    super.attachments,
    super.notes,
    super.questions,
    super.quizId,
    super.assignmentId,
  });

  factory LessonModel.fromJson(Map<String, dynamic> json) {
    final attachmentsRaw = json['attachments'];
    final attachments = <LessonAttachmentModel>[];
    if (attachmentsRaw is List) {
      for (final item in attachmentsRaw) {
        if (item is Map) {
          attachments.add(
            LessonAttachmentModel.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    final notesRaw = json['notes'];
    final notes = <LessonNoteModel>[];
    if (notesRaw is List) {
      for (final item in notesRaw) {
        if (item is Map) {
          notes.add(
            LessonNoteModel.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    final questionsRaw = json['questions'];
    final questions = <LessonQuestionModel>[];
    if (questionsRaw is List) {
      for (final item in questionsRaw) {
        if (item is Map) {
          questions.add(
            LessonQuestionModel.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    final bunny = json['bunny'] ?? json['bunnyStream'];
    final bunnyMap = bunny is Map ? Map<String, dynamic>.from(bunny) : null;
    final video = json['video'];
    final videoMap = video is Map ? Map<String, dynamic>.from(video) : null;

    return LessonModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      order: _asInt(json['order']),
      durationMinutes: _asDoubleOrNull(json['durationMinutes']),
      videoUrl: _asVideoUrl(
        json['videoUrl'] ??
            json['video_url'] ??
            videoMap?['signedPlaylistUrl'] ??
            videoMap?['playlistUrl'] ??
            videoMap?['url'],
      ),
      bunnyVideoId: _asOptionalString(
        videoMap?['videoId'] ??
            videoMap?['videoGuid'] ??
            videoMap?['id'] ??
            json['bunnyVideoId'] ??
            json['videoGuid'] ??
            json['videoId'] ??
            json['bunny_video_id'] ??
            bunnyMap?['videoId'] ??
            bunnyMap?['id'],
      ),
      bunnyLibraryId: _asPositiveIntOrNull(
        videoMap?['libraryId'] ??
            json['bunnyLibraryId'] ??
            json['libraryId'] ??
            json['bunny_library_id'] ??
            bunnyMap?['libraryId'],
      ),
      playbackToken: _asOptionalString(
        videoMap?['playbackToken'] ??
            videoMap?['token'] ??
            json['playbackToken'] ??
            json['embedToken'] ??
            bunnyMap?['token'] ??
            bunnyMap?['playbackToken'],
      ),
      playbackExpires: _asPositiveIntOrNull(
        videoMap?['expires'] ??
            videoMap?['tokenExpires'] ??
            json['expires'] ??
            json['tokenExpires'] ??
            json['playbackExpires'] ??
            bunnyMap?['expires'],
      ),
      embedUrl: _asOptionalString(
        videoMap?['embedUrl'] ??
            json['embedUrl'] ??
            json['playbackEmbedUrl'] ??
            json['bunnyEmbedUrl'] ??
            bunnyMap?['embedUrl'],
      ),
      thumbnailUrl: parseLessonThumbnailFromMap(json),
      aboutText: json['aboutText']?.toString(),
      locked: json['locked'] == true,
      isCompleted: _readIsCompleted(json),
      lastPositionSeconds: _readLastPositionSeconds(json),
      attachments: attachments,
      notes: notes,
      questions: questions,
      quizId: _nullableId(json['quizId']),
      assignmentId: _nullableId(json['assignmentId']),
    );
  }
}

bool _readIsCompleted(Map<String, dynamic> json) {
  if (json['isCompleted'] == true) return true;
  final progress = json['progress'];
  if (progress is Map && progress['isCompleted'] == true) return true;
  if (json['completed'] == true) return true;
  return false;
}

int _readLastPositionSeconds(Map<String, dynamic> json) {
  final progress = json['progress'];
  final nested = progress is Map
      ? (progress['lastPositionSeconds'] ??
          progress['positionSeconds'] ??
          progress['seconds'] ??
          progress['lastPosition'])
      : null;
  return _asInt(
    json['lastPositionSeconds'] ??
        json['progressSeconds'] ??
        json['lastPosition'] ??
        json['positionSeconds'] ??
        json['watchedSeconds'] ??
        nested,
  );
}

String? _asVideoUrl(dynamic value) {
  if (value == null) return null;
  if (value is String) {
    final trimmed = value.trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') return null;
    return trimmed;
  }
  if (value is Map) {
    return _asVideoUrl(value['url'] ?? value['src'] ?? value['href']);
  }
  final trimmed = value.toString().trim();
  if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') return null;
  return trimmed;
}

String? _nullableId(dynamic value) {
  if (value == null) return null;
  if (value is Map) {
    return _nullableId(
      value[r'$oid'] ?? value['_id'] ?? value['id'] ?? value['oid'],
    );
  }
  return _asOptionalString(value);
}

String? _asOptionalString(dynamic value) {
  if (value == null) return null;
  final trimmed = value.toString().trim();
  if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') return null;
  return trimmed;
}

int? _asPositiveIntOrNull(dynamic value) {
  if (value == null) return null;
  final parsed = value is int
      ? value
      : value is num
          ? value.toInt()
          : int.tryParse(value.toString());
  if (parsed == null || parsed <= 0) return null;
  return parsed;
}

double? _asDoubleOrNull(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

DateTime? _parseDateTime(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  return DateTime.tryParse(value.toString());
}
