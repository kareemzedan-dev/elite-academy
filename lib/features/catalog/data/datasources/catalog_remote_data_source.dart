import 'package:elite_academy/features/catalog/data/models/banner_model.dart';
import 'package:elite_academy/features/catalog/data/models/category_model.dart';
import 'package:elite_academy/features/catalog/data/models/course_detail_model.dart';
import 'package:elite_academy/features/catalog/data/models/course_model.dart';
import 'package:elite_academy/features/catalog/data/models/course_reviews_model.dart';

abstract class CatalogRemoteDataSource {
  Future<List<CategoryModel>> getCategories();

  Future<List<CourseModel>> getCourses({
    String section = 'all',
    String? categoryId,
    int? limit,
    int? page,
  });

  /// Total courses matching filters from response `pagination.total`.
  Future<int> getCoursesTotal({
    String section = 'all',
    String? categoryId,
  });

  Future<CourseDetailModel> getCourseById(String id);

  Future<CourseReviewsModel> getCourseReviews(String courseId);

  Future<List<BannerModel>> getBanners();
}
