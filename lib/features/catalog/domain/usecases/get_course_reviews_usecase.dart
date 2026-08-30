import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/catalog/domain/entities/course_reviews_entity.dart';
import 'package:elite_academy/features/catalog/domain/repositories/catalog_repository.dart';

class GetCourseReviewsUseCase {
  GetCourseReviewsUseCase(this._repository);

  final CatalogRepository _repository;

  Future<Result<CourseReviewsEntity>> call(String courseId) {
    return _repository.getCourseReviews(courseId);
  }
}
