import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/catalog/domain/entities/banner_entity.dart';
import 'package:elite_academy/features/catalog/domain/entities/category_entity.dart';
import 'package:elite_academy/features/catalog/domain/entities/course_detail_entity.dart';
import 'package:elite_academy/features/catalog/domain/entities/course_entity.dart';
import 'package:elite_academy/features/catalog/domain/entities/course_reviews_entity.dart';

abstract class CatalogRepository {
  Future<Result<List<CategoryEntity>>> getCategories();

  Future<Result<List<CourseEntity>>> getCourses({
    String section = 'all',
    String? categoryId,
  });

  Future<Result<CourseDetailEntity>> getCourseById(String id);

  Future<Result<CourseReviewsEntity>> getCourseReviews(String courseId);

  Future<Result<List<BannerEntity>>> getBanners();
}
