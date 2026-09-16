import 'package:elite_academy/features/catalog/domain/entities/course_entity.dart';
import 'package:elite_academy/features/catalog/domain/entities/instructor_entity.dart';

class CourseIncludesEntity {
  const CourseIncludesEntity({
    required this.lecturesCount,
    required this.hasPdfSummaries,
    required this.hasCertificate,
    this.accessDurationMonths,
  });

  final int lecturesCount;
  final bool hasPdfSummaries;
  final bool hasCertificate;
  final int? accessDurationMonths;
}

class CurriculumLessonEntity {
  const CurriculumLessonEntity({
    required this.id,
    required this.title,
    required this.order,
    this.durationMinutes,
    this.videoUrl,
    this.aboutText,
    required this.locked,
    this.isCompleted = false,
    this.isFreeTrial = false,
    this.thumbnailUrl,
  });

  final String id;
  final String title;
  final int order;
  final double? durationMinutes;
  final String? videoUrl;
  final String? aboutText;
  final bool locked;
  final bool isCompleted;
  final bool isFreeTrial;
  final String? thumbnailUrl;
}

class CurriculumSectionEntity {
  const CurriculumSectionEntity({
    required this.id,
    required this.title,
    required this.order,
    required this.lessons,
  });

  final String id;
  final String title;
  final int order;
  final List<CurriculumLessonEntity> lessons;
}

/// Full course payload from GET /guest/courses/{id} (list [CourseEntity] stays lean).
class CourseDetailEntity extends CourseEntity {
  const CourseDetailEntity({
    required super.id,
    required super.title,
    super.slug,
    super.categoryId,
    this.instructorId,
    this.instructor,
    required super.price,
    required super.currency,
    required super.ratingAvg,
    required super.ratingCount,
    super.thumbnailUrl,
    required super.isFeatured,
    required super.isRecommended,
    super.shortDescription,
    this.aboutDescription,
    this.whatYouWillLearn = const [],
    this.includes,
    this.curriculum = const [],
  });

  final String? instructorId;
  final InstructorEntity? instructor;
  final String? aboutDescription;
  final List<String> whatYouWillLearn;
  final CourseIncludesEntity? includes;
  final List<CurriculumSectionEntity> curriculum;
}
