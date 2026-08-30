import 'package:elite_academy/features/learning/domain/entities/enrollment_entity.dart';

class EnrollmentProgressModel extends EnrollmentProgressEntity {
  const EnrollmentProgressModel({
    required super.percent,
    required super.lessonsCompletedCount,
    required super.totalLessons,
    required super.timeSpentSeconds,
    super.lastActivityAt,
  });

  factory EnrollmentProgressModel.fromJson(Map<String, dynamic> json) {
    return EnrollmentProgressModel(
      percent: _asDouble(json['percent']),
      lessonsCompletedCount: _asInt(json['lessonsCompletedCount']),
      totalLessons: _asInt(json['totalLessons']),
      timeSpentSeconds: _asInt(json['timeSpentSeconds']),
      lastActivityAt: _parseDateTime(json['lastActivityAt']),
    );
  }
}

class EnrollmentCourseInfoModel extends EnrollmentCourseInfo {
  const EnrollmentCourseInfoModel({
    required super.id,
    required super.title,
    super.thumbnailUrl,
    super.ratingAvg,
    super.ratingCount,
    super.aboutDescription,
    super.lecturesCount,
    super.hoursCount,
  });

  factory EnrollmentCourseInfoModel.fromJson(Map<String, dynamic> json) {
    final includes = json['includes'];
    int? lecturesCount;
    int? hoursCount;
    if (includes is Map) {
      lecturesCount = _asInt(includes['lecturesCount']);
      final accessMonths = _asDouble(includes['accessDurationMonths']);
      if (accessMonths > 0) {
        hoursCount = accessMonths.round();
      }
    }
    lecturesCount ??= _asIntOrNull(json['lecturesCount']);
    hoursCount ??= _asIntOrNull(json['hoursCount']);

    return EnrollmentCourseInfoModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      thumbnailUrl: json['thumbnailUrl']?.toString(),
      ratingAvg: _asDouble(json['ratingAvg']),
      ratingCount: _asInt(json['ratingCount']),
      aboutDescription: (json['aboutDescription'] ?? json['aboutText'])
          ?.toString(),
      lecturesCount: lecturesCount,
      hoursCount: hoursCount,
    );
  }
}

class CurriculumItemModel extends CurriculumItemEntity {
  const CurriculumItemModel({
    required super.id,
    required super.title,
    required super.type,
    super.order,
    super.durationMinutes,
    super.locked,
    super.isCompleted,
    super.subtitle,
  });

  factory CurriculumItemModel.fromJson(Map<String, dynamic> json) {
    final type = _parseItemType(json);
    final duration = _asDoubleOrNull(json['durationMinutes']);
    final subtitle = json['subtitle']?.toString() ??
        (duration != null ? '${duration.round()} min' : null);

    return CurriculumItemModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? json['text'] ?? '').toString(),
      type: type,
      order: _asInt(json['order']),
      durationMinutes: duration,
      locked: json['locked'] == true,
      isCompleted: json['isCompleted'] == true || json['completed'] == true,
      subtitle: subtitle,
    );
  }

  static CurriculumItemType _parseItemType(Map<String, dynamic> json) {
    final raw = (json['type'] ?? json['itemType'] ?? 'lesson')
        .toString()
        .toLowerCase();
    return switch (raw) {
      'quiz' || 'test' => CurriculumItemType.quiz,
      'assignment' || 'homework' => CurriculumItemType.assignment,
      _ => CurriculumItemType.lesson,
    };
  }
}

class CurriculumSectionModel extends CurriculumSectionEntity {
  const CurriculumSectionModel({
    required super.id,
    required super.title,
    super.order,
    super.items,
  });

  factory CurriculumSectionModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] ?? json['lessons'] ?? const [];
    final items = <CurriculumItemModel>[];
    if (rawItems is List) {
      for (final item in rawItems) {
        if (item is Map) {
          items.add(
            CurriculumItemModel.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    // Optional sibling quiz/assignment arrays on a section.
    for (final key in ['quizzes', 'assignments']) {
      final list = json[key];
      if (list is! List) continue;
      for (final item in list) {
        if (item is! Map) continue;
        final map = Map<String, dynamic>.from(item);
        map['type'] ??= key == 'quizzes' ? 'quiz' : 'assignment';
        items.add(CurriculumItemModel.fromJson(map));
      }
    }

    items.sort((a, b) => a.order.compareTo(b.order));

    return CurriculumSectionModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      order: _asInt(json['order']),
      items: items,
    );
  }
}

class EnrollmentModel extends EnrollmentEntity {
  const EnrollmentModel({
    required super.id,
    required super.userId,
    required super.courseId,
    super.orderId,
    required super.status,
    required super.progress,
    required super.enrolledAt,
    super.completedAt,
    super.course,
    super.curriculum,
  });

  factory EnrollmentModel.fromJson(Map<String, dynamic> json) {
    final progressJson = json['progress'];
    final progress = progressJson is Map<String, dynamic>
        ? EnrollmentProgressModel.fromJson(progressJson)
        : progressJson is Map
            ? EnrollmentProgressModel.fromJson(
                Map<String, dynamic>.from(progressJson),
              )
            : const EnrollmentProgressModel(
                percent: 0,
                lessonsCompletedCount: 0,
                totalLessons: 0,
                timeSpentSeconds: 0,
              );

    final courseJson = json['course'] ?? json['courseId'];
    EnrollmentCourseInfoModel? course;
    if (courseJson is Map) {
      course = EnrollmentCourseInfoModel.fromJson(
        Map<String, dynamic>.from(courseJson),
      );
    }

    final curriculum = _parseCurriculum(json, courseJson);

    return EnrollmentModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      userId: (json['userId'] ?? '').toString(),
      courseId: _extractCourseId(json),
      orderId: json['orderId']?.toString(),
      status: EnrollmentStatus.fromString(
        (json['status'] ?? 'active').toString(),
      ),
      progress: progress,
      enrolledAt: _parseDateTime(json['enrolledAt']) ?? DateTime.now(),
      completedAt: _parseDateTime(json['completedAt']),
      course: course,
      curriculum: curriculum,
    );
  }

  static List<CurriculumSectionModel> _parseCurriculum(
    Map<String, dynamic> json,
    dynamic courseJson,
  ) {
    final candidates = <dynamic>[
      json['curriculum'],
      json['sections'],
      if (courseJson is Map) courseJson['curriculum'],
      if (courseJson is Map) courseJson['sections'],
    ];

    for (final candidate in candidates) {
      if (candidate is! List || candidate.isEmpty) continue;
      final sections = <CurriculumSectionModel>[];
      for (final item in candidate) {
        if (item is Map) {
          sections.add(
            CurriculumSectionModel.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
      sections.sort((a, b) => a.order.compareTo(b.order));
      if (sections.isNotEmpty) return sections;
    }
    return const [];
  }

  static String _extractCourseId(Map<String, dynamic> json) {
    final courseId = json['courseId'];
    if (courseId is String) return courseId;
    if (courseId is Map) {
      return (courseId['_id'] ?? courseId['id'] ?? '').toString();
    }
    final course = json['course'];
    if (course is Map) {
      return (course['_id'] ?? course['id'] ?? '').toString();
    }
    return '';
  }
}

double _asDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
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

int? _asIntOrNull(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

DateTime? _parseDateTime(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  return DateTime.tryParse(value.toString());
}
