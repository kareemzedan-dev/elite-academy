enum CourseDetailsTab { about, content, reviews }

enum LessonType { video, locked, pdf }

class CourseIncludeItem {
  const CourseIncludeItem({
    required this.iconAsset,
    required this.labelKey,
    this.labelArgs,
  });

  final String iconAsset;
  final String labelKey;
  final List<String>? labelArgs;
}

class CourseLesson {
  const CourseLesson({
    required this.titleKey,
    required this.type,
    this.durationKey,
    this.lessonId,
    this.videoUrl,
    this.thumbnailUrl,
    this.isFreeTrial = false,
  });

  final String titleKey;
  final LessonType type;
  final String? durationKey;
  final String? lessonId;
  final String? videoUrl;
  final String? thumbnailUrl;
  final bool isFreeTrial;
}

class CourseSection {
  const CourseSection({
    required this.id,
    required this.titleKey,
    required this.lessonsCount,
    required this.lessons,
  });

  final String id;
  final String titleKey;
  final int lessonsCount;
  final List<CourseLesson> lessons;
}

class CourseReview {
  const CourseReview({
    required this.nameKey,
    required this.dateKey,
    required this.bodyKey,
    required this.rating,
    this.avatarUrl,
  });

  final String nameKey;
  final String dateKey;
  final String bodyKey;
  final double rating;

  /// Remote avatar URL when the API provides one; otherwise null → initial.
  final String? avatarUrl;
}

class CourseDetailsData {
  const CourseDetailsData({
    required this.titleKey,
    required this.imageAsset,
    required this.price,
    required this.rating,
    required this.reviewsScore,
    required this.instructorNameKey,
    required this.instructorTitleKey,
    required this.instructorAvatar,
    required this.aboutKey,
    required this.includes,
    required this.learningPoints,
    required this.sections,
    required this.reviews,
    required this.averageRating,
    required this.totalReviews,
    required this.ratingBreakdown,
    this.categoryId,
    this.courseId,
    this.instructorId,
  });

  final String titleKey;
  final String imageAsset;
  final String price;
  final double rating;
  final double reviewsScore;
  final String instructorNameKey;
  final String instructorTitleKey;

  /// Instructor image URL or empty; UI uses [UserAvatar] / network handling.
  final String instructorAvatar;
  final String aboutKey;
  final List<CourseIncludeItem> includes;
  final List<String> learningPoints;
  final List<CourseSection> sections;
  final List<CourseReview> reviews;
  final double averageRating;
  final int totalReviews;

  /// Stars 5→1 mapped to counts.
  final Map<int, int> ratingBreakdown;

  /// Catalog category id — used only for themed image fallbacks.
  final String? categoryId;

  /// Course id — stable seed for fallback variety when category is unknown.
  final String? courseId;

  /// Populated instructor `_id` from course detail — required to open instructor chat.
  final String? instructorId;
}
