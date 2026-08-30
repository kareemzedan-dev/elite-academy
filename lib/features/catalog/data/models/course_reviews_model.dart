import 'package:elite_academy/features/catalog/domain/entities/course_reviews_entity.dart';

class CourseReviewModel extends CourseReviewEntity {
  const CourseReviewModel({
    required super.id,
    required super.courseId,
    required super.userId,
    required super.rating,
    super.comment,
    super.createdAt,
  });

  factory CourseReviewModel.fromJson(Map<String, dynamic> json) {
    DateTime? createdAt;
    final raw = json['createdAt']?.toString();
    if (raw != null && raw.isNotEmpty) {
      createdAt = DateTime.tryParse(raw);
    }
    return CourseReviewModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      courseId: (json['courseId'] ?? '').toString(),
      userId: (json['userId'] ?? '').toString(),
      rating: _asInt(json['rating']),
      comment: json['comment']?.toString(),
      createdAt: createdAt,
    );
  }

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}

class CourseReviewsModel extends CourseReviewsEntity {
  const CourseReviewsModel({
    required super.items,
    required super.histogram,
  });

  factory CourseReviewsModel.fromJson(Map<String, dynamic> json) {
    final itemsRaw = json['items'];
    final items = <CourseReviewEntity>[];
    if (itemsRaw is List) {
      for (final item in itemsRaw.whereType<Map>()) {
        items.add(
          CourseReviewModel.fromJson(Map<String, dynamic>.from(item)),
        );
      }
    }

    final histogram = <int, int>{1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    final histRaw = json['histogram'];
    if (histRaw is Map) {
      histRaw.forEach((key, value) {
        final star = int.tryParse(key.toString()) ?? 0;
        if (star >= 1 && star <= 5) {
          histogram[star] = value is int
              ? value
              : (value is num
                  ? value.toInt()
                  : int.tryParse(value?.toString() ?? '') ?? 0);
        }
      });
    }

    return CourseReviewsModel(items: items, histogram: histogram);
  }
}
