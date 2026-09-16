import 'package:elite_academy/core/utils/mongo_id.dart';
import 'package:elite_academy/features/catalog/domain/entities/course_detail_entity.dart';
import 'package:elite_academy/features/catalog/domain/entities/instructor_entity.dart';
import 'package:elite_academy/features/lesson_player/domain/lesson_playback_resolver.dart';

class CourseDetailModel extends CourseDetailEntity {
  const CourseDetailModel({
    required super.id,
    required super.title,
    super.slug,
    super.categoryId,
    super.instructorId,
    super.instructor,
    required super.price,
    required super.currency,
    required super.ratingAvg,
    required super.ratingCount,
    super.thumbnailUrl,
    required super.isFeatured,
    required super.isRecommended,
    super.shortDescription,
    super.aboutDescription,
    super.whatYouWillLearn,
    super.includes,
    super.curriculum,
  });

  factory CourseDetailModel.fromJson(Map<String, dynamic> json) {
    final includesJson = json['includes'];
    CourseIncludesEntity? includes;
    if (includesJson is Map) {
      final map = Map<String, dynamic>.from(includesJson);
      includes = CourseIncludesEntity(
        lecturesCount: _asInt(map['lecturesCount']),
        hasPdfSummaries: map['hasPdfSummaries'] == true,
        hasCertificate: map['hasCertificate'] == true,
        accessDurationMonths: map['accessDurationMonths'] == null
            ? null
            : _asInt(map['accessDurationMonths']),
      );
    }

    final curriculumRaw = json['curriculum'];
    final curriculum = <CurriculumSectionEntity>[];
    if (curriculumRaw is List) {
      for (final section in curriculumRaw.whereType<Map>()) {
        final sectionMap = Map<String, dynamic>.from(section);
        final lessonsRaw = sectionMap['lessons'];
        final lessons = <CurriculumLessonEntity>[];
        if (lessonsRaw is List) {
          for (final lesson in lessonsRaw.whereType<Map>()) {
            final lessonMap = Map<String, dynamic>.from(lesson);
            lessons.add(
              CurriculumLessonEntity(
                id: (lessonMap['_id'] ?? lessonMap['id'] ?? '').toString(),
                title: (lessonMap['title'] ?? '').toString(),
                order: _asInt(lessonMap['order']),
                durationMinutes: lessonMap['durationMinutes'] == null
                    ? null
                    : _asDouble(lessonMap['durationMinutes']),
                videoUrl: lessonMap['videoUrl']?.toString(),
                aboutText: lessonMap['aboutText']?.toString(),
                locked: lessonMap['locked'] == true,
                isCompleted: lessonMap['isCompleted'] == true,
                isFreeTrial: lessonMap['isFreeTrial'] == true,
                thumbnailUrl: parseLessonThumbnailFromMap(lessonMap),
              ),
            );
          }
        }
        lessons.sort((a, b) => a.order.compareTo(b.order));
        curriculum.add(
          CurriculumSectionEntity(
            id: (sectionMap['_id'] ?? sectionMap['id'] ?? '').toString(),
            title: (sectionMap['title'] ?? '').toString(),
            order: _asInt(sectionMap['order']),
            lessons: lessons,
          ),
        );
      }
    }
    curriculum.sort((a, b) => a.order.compareTo(b.order));

    final learnRaw = json['whatYouWillLearn'];
    final whatYouWillLearn = learnRaw is List
        ? learnRaw.map((e) => e.toString()).where((e) => e.isNotEmpty).toList()
        : const <String>[];

    final instructorParsed = _parseInstructor(json['instructorId']);

    return CourseDetailModel(
      id: extractMongoId(json['_id'] ?? json['id']),
      title: (json['title'] ?? '').toString(),
      slug: json['slug']?.toString(),
      categoryId: _asId(json['categoryId']),
      instructorId: instructorParsed.$1,
      instructor: instructorParsed.$2,
      price: _asDouble(json['price']),
      currency: (json['currency'] ?? 'JOD').toString(),
      ratingAvg: _asDouble(json['ratingAvg']),
      ratingCount: _asInt(json['ratingCount']),
      thumbnailUrl: json['thumbnailUrl']?.toString(),
      isFeatured: json['isFeatured'] == true,
      isRecommended: json['isRecommended'] == true,
      shortDescription: json['shortDescription']?.toString(),
      aboutDescription: json['aboutDescription']?.toString(),
      whatYouWillLearn: whatYouWillLearn,
      includes: includes,
      curriculum: curriculum,
    );
  }

  /// `instructorId` may be a string id or a populated instructor object.
  static (String?, InstructorEntity?) _parseInstructor(dynamic raw) {
    if (raw == null) return (null, null);
    if (raw is Map) {
      final map = Map<String, dynamic>.from(raw);
      final id = extractMongoId(map['_id'] ?? map['id']);
      final fullName = (map['fullName'] ?? map['name'] ?? '').toString().trim();
      final instructor = InstructorEntity(
        id: id,
        fullName: fullName,
        title: map['title']?.toString(),
        avatarUrl: map['avatarUrl']?.toString(),
        bio: map['bio']?.toString(),
      );
      return (id.isEmpty ? null : id, instructor);
    }
    final id = extractMongoId(raw);
    return (id.isEmpty ? null : id, null);
  }

  static String? _asId(dynamic raw) {
    final id = extractMongoId(raw);
    return id.isEmpty ? null : id;
  }

  static double _asDouble(dynamic value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
