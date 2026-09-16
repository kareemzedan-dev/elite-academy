import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/features/catalog/domain/entities/course_detail_entity.dart';
import 'package:elite_academy/features/catalog/domain/entities/course_reviews_entity.dart';
import 'package:elite_academy/features/course_details/domain/entities/course_details_data.dart';
import 'package:elite_academy/features/lesson_player/domain/lesson_playback_resolver.dart';

/// Maps catalog API models into the existing course-details UI entity.
///
/// UI fields named `*Key` historically held localization keys. API text is
/// stored as plain strings and displayed via `trOrRaw()` / `displayText()`.
CourseDetailsData mapCourseDetails({
  required CourseDetailEntity course,
  required CourseReviewsEntity reviews,
}) {
  final includes = <CourseIncludeItem>[];
  final apiIncludes = course.includes;
  if (apiIncludes != null) {
    if (apiIncludes.lecturesCount > 0) {
      includes.add(
        CourseIncludeItem(
          iconAsset: AssetsManager.videoPlayIcon,
          labelKey: 'course_details_include_lectures',
          labelArgs: ['${apiIncludes.lecturesCount}'],
        ),
      );
    }
    if (apiIncludes.hasPdfSummaries) {
      includes.add(
        const CourseIncludeItem(
          iconAsset: AssetsManager.documentIcon,
          labelKey: 'course_details_include_pdfs',
        ),
      );
    }
    if (apiIncludes.hasCertificate) {
      includes.add(
        const CourseIncludeItem(
          iconAsset: AssetsManager.medalStarIcon,
          labelKey: 'course_details_include_certificate',
        ),
      );
    }
    final months = apiIncludes.accessDurationMonths;
    if (months != null && months > 0) {
      includes.add(
        CourseIncludeItem(
          iconAsset: AssetsManager.clockIcon,
          labelKey: 'course_details_include_access',
          labelArgs: ['$months'],
        ),
      );
    }
  }

  final sections = course.curriculum.map((section) {
    final lessons = section.lessons.map((lesson) {
      final LessonType type;
      if (lesson.isFreeTrial && !lesson.locked) {
        // Free-trial lessons arrive unlocked from the API.
        type = LessonType.video;
      } else if (lesson.locked) {
        type = LessonType.locked;
      } else {
        type = LessonType.video;
      }
      final minutes = lesson.durationMinutes;
      return CourseLesson(
        titleKey: lesson.title,
        type: type,
        durationKey: minutes == null ? null : '${minutes.round()} min',
        lessonId: lesson.id,
        videoUrl: lesson.videoUrl,
        thumbnailUrl: lesson.thumbnailUrl ??
            resolveVideoThumbnail(videoUrl: lesson.videoUrl),
        isFreeTrial: lesson.isFreeTrial,
      );
    }).toList();

    return CourseSection(
      id: section.id,
      titleKey: section.title,
      lessonsCount: lessons.length,
      lessons: lessons,
    );
  }).toList();

  final mappedReviews = reviews.items.map((review) {
    final dateLabel =
        review.createdAt == null ? '' : _formatDate(review.createdAt!);
    return CourseReview(
      // Reviews API currently exposes userId only — no invented display name.
      nameKey: '',
      dateKey: dateLabel,
      bodyKey: (review.comment ?? '').trim(),
      rating: review.rating.toDouble(),
      avatarUrl: null,
    );
  }).toList();

  final instructor = course.instructor;
  final instructorName = (instructor?.fullName ?? '').trim();
  final instructorTitle = (instructor?.title ?? '').trim();
  final instructorAvatar = instructor?.avatarUrl?.trim() ?? '';

  final about = (course.aboutDescription ?? course.shortDescription ?? '')
      .trim();

  return CourseDetailsData(
    titleKey: course.title,
    imageAsset: course.thumbnailUrl?.trim() ?? '',
    price: course.price.toStringAsFixed(2),
    rating: course.ratingAvg,
    reviewsScore: course.ratingCount.toDouble(),
    instructorNameKey: instructorName,
    instructorTitleKey: instructorTitle,
    instructorAvatar: instructorAvatar,
    aboutKey: about,
    includes: includes,
    learningPoints: course.whatYouWillLearn,
    sections: sections,
    reviews: mappedReviews,
    averageRating: course.ratingAvg,
    totalReviews: course.ratingCount,
    categoryId: course.categoryId,
    courseId: course.id,
    instructorId: course.instructorId,
    ratingBreakdown: {
      5: reviews.histogram[5] ?? 0,
      4: reviews.histogram[4] ?? 0,
      3: reviews.histogram[3] ?? 0,
      2: reviews.histogram[2] ?? 0,
      1: reviews.histogram[1] ?? 0,
    },
  );
}

String _formatDate(DateTime date) {
  final local = date.toLocal();
  final y = local.year.toString().padLeft(4, '0');
  final m = local.month.toString().padLeft(2, '0');
  final d = local.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}
