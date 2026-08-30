import 'package:elite_academy/features/course_home/domain/entities/course_home_data.dart';
import 'package:elite_academy/features/learning/domain/entities/enrollment_entity.dart';

class EnrollmentToCourseHomeMapper {
  EnrollmentToCourseHomeMapper._();

  static CourseHomeData map(EnrollmentEntity enrollment) {
    final course = enrollment.course;
    final progress = enrollment.progress;
    final percent = (progress.percent / 100).clamp(0.0, 1.0);
    final timeSpentMinutes = (progress.timeSpentSeconds / 60).round();
    final lastActivity = progress.lastActivityAt;
    final lastActivityLabel = lastActivity == null
        ? '-'
        : '${lastActivity.year}-${lastActivity.month.toString().padLeft(2, '0')}-${lastActivity.day.toString().padLeft(2, '0')}';

    final thumbnail =
        (course?.thumbnailUrl ?? enrollment.courseThumbnailUrl)?.trim() ?? '';

    return CourseHomeData(
      titleKey: course?.title ?? enrollment.courseTitle,
      imageAsset: thumbnail,
      progress: percent,
      completedLessons: progress.lessonsCompletedCount,
      totalLessons: progress.totalLessons,
      aboutKey: course?.aboutDescription ?? 'course_home_about_body',
      rating: course?.ratingAvg ?? enrollment.courseRatingAvg,
      userRating: 0,
      lecturesCount: course?.lecturesCount ?? progress.totalLessons,
      hoursCount: course?.hoursCount ?? (timeSpentMinutes / 60).ceil(),
      stats: [
        CourseHomeStat(
          kind: CourseHomeStatKind.completedLessons,
          labelKey: 'course_home_stat_completed',
          valueKey:
              '${progress.lessonsCompletedCount}/${progress.totalLessons}',
        ),
        CourseHomeStat(
          kind: CourseHomeStatKind.timeSpent,
          labelKey: 'course_home_stat_time',
          valueKey: '$timeSpentMinutes min',
        ),
        CourseHomeStat(
          kind: CourseHomeStatKind.lastActivity,
          labelKey: 'course_home_stat_activity',
          valueKey: lastActivityLabel,
        ),
      ],
      sections: enrollment.curriculum.map(_mapSection).toList(),
    );
  }

  static CourseHomeSection _mapSection(CurriculumSectionEntity section) {
    return CourseHomeSection(
      id: section.id,
      titleKey: section.title,
      subtitleKey: '${section.items.length} items',
      items: section.items.map(_mapItem).toList(),
    );
  }

  static CourseHomeItem _mapItem(CurriculumItemEntity item) {
    final type = switch (item.type) {
      CurriculumItemType.lesson => CourseHomeItemType.lesson,
      CurriculumItemType.quiz => CourseHomeItemType.quiz,
      CurriculumItemType.assignment => CourseHomeItemType.assignment,
    };

    final state = item.locked
        ? CourseHomeItemState.locked
        : item.isCompleted
            ? CourseHomeItemState.completed
            : CourseHomeItemState.active;

    return CourseHomeItem(
      id: item.id,
      titleKey: item.title,
      subtitleKey: item.subtitle ?? '',
      type: type,
      state: state,
    );
  }
}
