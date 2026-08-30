import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/features/catalog/data/datasources/catalog_remote_data_source.dart';
import 'package:elite_academy/features/catalog/domain/entities/banner_entity.dart';
import 'package:elite_academy/features/catalog/domain/entities/category_entity.dart';
import 'package:elite_academy/features/catalog/domain/entities/course_detail_entity.dart';
import 'package:elite_academy/features/catalog/domain/entities/course_entity.dart';
import 'package:elite_academy/features/catalog/domain/entities/course_reviews_entity.dart';
import 'package:elite_academy/features/catalog/domain/repositories/catalog_repository.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  CatalogRepositoryImpl({required CatalogRemoteDataSource remote})
      : _remote = remote;

  final CatalogRemoteDataSource _remote;

  @override
  Future<Result<List<CategoryEntity>>> getCategories() async {
    try {
      final categories = await _remote.getCategories();
      // Category payloads do not include course counts; use courses pagination
      // `total` filtered by each categoryId (real backend field).
      final enriched = await Future.wait(
        categories.map((category) async {
          if (category.courseCount > 0) return category;
          final total = await _remote.getCoursesTotal(categoryId: category.id);
          return category.copyWith(courseCount: total);
        }),
      );
      return Success(enriched);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<List<CourseEntity>>> getCourses({
    String section = 'all',
    String? categoryId,
  }) async {
    try {
      final courses = await _remote.getCourses(
        section: section,
        categoryId: categoryId,
      );
      return Success(courses);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<CourseDetailEntity>> getCourseById(String id) async {
    try {
      final course = await _remote.getCourseById(id);
      return Success(course);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<CourseReviewsEntity>> getCourseReviews(String courseId) async {
    try {
      final reviews = await _remote.getCourseReviews(courseId);
      return Success(reviews);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<List<BannerEntity>>> getBanners() async {
    try {
      final banners = await _remote.getBanners();
      // Student app only surfaces active banners.
      final active = banners.where((b) => b.isActive).toList(growable: false);
      return Success(active);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }
}
