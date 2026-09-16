import 'package:elite_academy/core/utils/mongo_id.dart';
import 'package:elite_academy/features/catalog/domain/entities/course_entity.dart';

class CourseModel extends CourseEntity {
  const CourseModel({
    required super.id,
    required super.title,
    super.slug,
    super.categoryId,
    required super.price,
    required super.currency,
    required super.ratingAvg,
    required super.ratingCount,
    super.thumbnailUrl,
    required super.isFeatured,
    required super.isRecommended,
    super.shortDescription,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    final categoryId = extractMongoId(json['categoryId']);
    return CourseModel(
      id: extractMongoId(json['_id'] ?? json['id']),
      title: (json['title'] ?? '').toString(),
      slug: json['slug']?.toString(),
      categoryId: categoryId.isEmpty ? null : categoryId,
      price: _asDouble(json['price']),
      currency: (json['currency'] ?? 'JOD').toString(),
      ratingAvg: _asDouble(json['ratingAvg']),
      ratingCount: _asInt(json['ratingCount']),
      thumbnailUrl: json['thumbnailUrl']?.toString(),
      isFeatured: json['isFeatured'] == true,
      isRecommended: json['isRecommended'] == true,
      shortDescription: json['shortDescription']?.toString(),
    );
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
