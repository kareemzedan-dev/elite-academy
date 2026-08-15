import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/features/course_details/domain/entities/course_details_data.dart';

class CourseDetailsDemoData {
  CourseDetailsDemoData._();

  static const CourseDetailsData demo = CourseDetailsData(
    titleKey: 'course_details_title_digital',
    imageAsset: AssetsManager.userAvatar,
    price: '99.00',
    rating: 5.0,
    reviewsScore: 4.8,
    instructorNameKey: 'course_details_instructor_name',
    instructorTitleKey: 'course_details_instructor_title',
    instructorAvatar: AssetsManager.teacherAvatar,
    aboutKey: 'course_details_about_body',
    includes: [
      CourseIncludeItem(
        // video-play asset (clapper / video file) — not the plain play circle.
        iconAsset: AssetsManager.videoPlayIcon,
        labelKey: 'course_details_include_lectures',
      ),
      CourseIncludeItem(
        // document-text with top-right fold — matches About reference orientation.
        iconAsset: AssetsManager.documentIcon,
        labelKey: 'course_details_include_pdfs',
      ),
      CourseIncludeItem(
        iconAsset: AssetsManager.medalStarIcon,
        labelKey: 'course_details_include_certificate',
      ),
      CourseIncludeItem(
        iconAsset: AssetsManager.clockIcon,
        labelKey: 'course_details_include_access',
      ),
    ],
    learningPoints: [
      'course_details_learn_1',
      'course_details_learn_2',
      'course_details_learn_3',
      'course_details_learn_4',
      'course_details_learn_5',
    ],
    sections: [
      CourseSection(
        id: '1',
        titleKey: 'course_details_section_1',
        lessonsCount: 3,
        lessons: [
          CourseLesson(
            titleKey: 'course_details_lesson_1',
            type: LessonType.video,
            durationKey: 'course_details_duration_12',
          ),
          CourseLesson(
            titleKey: 'course_details_lesson_2',
            type: LessonType.locked,
            durationKey: 'course_details_duration_15',
          ),
          CourseLesson(
            titleKey: 'course_details_lesson_3',
            type: LessonType.pdf,
          ),
        ],
      ),
      CourseSection(
        id: '2',
        titleKey: 'course_details_section_2',
        lessonsCount: 5,
        lessons: [],
      ),
      CourseSection(
        id: '3',
        titleKey: 'course_details_section_3',
        lessonsCount: 4,
        lessons: [],
      ),
      CourseSection(
        id: '4',
        titleKey: 'course_details_section_4',
        lessonsCount: 6,
        lessons: [],
      ),
    ],
    reviews: [
      CourseReview(
        nameKey: 'course_details_reviewer_1',
        dateKey: 'course_details_review_date',
        bodyKey: 'course_details_review_body_1',
        rating: 5,
        avatarAsset: AssetsManager.userAvatar,
      ),
      CourseReview(
        nameKey: 'course_details_reviewer_2',
        dateKey: 'course_details_review_date',
        bodyKey: 'course_details_review_body_2',
        rating: 4,
        avatarAsset: AssetsManager.avatar,
      ),
    ],
    averageRating: 4.8,
    totalReviews: 213,
    ratingBreakdown: {
      5: 130,
      4: 45,
      3: 20,
      2: 10,
      1: 8,
    },
  );
}
