class CourseReviewEntity {
  const CourseReviewEntity({
    required this.id,
    required this.courseId,
    required this.userId,
    required this.rating,
    this.comment,
    this.createdAt,
  });

  final String id;
  final String courseId;
  final String userId;
  final int rating;
  final String? comment;
  final DateTime? createdAt;
}

class CourseReviewsEntity {
  const CourseReviewsEntity({
    required this.items,
    required this.histogram,
  });

  final List<CourseReviewEntity> items;

  /// Star → count (keys typically `"1"`…`"5"` from API).
  final Map<int, int> histogram;
}
