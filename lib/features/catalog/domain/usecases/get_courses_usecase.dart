import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/catalog/domain/entities/course_entity.dart';
import 'package:elite_academy/features/catalog/domain/repositories/catalog_repository.dart';

class GetCoursesUseCase {
  GetCoursesUseCase(this._repository);

  final CatalogRepository _repository;

  Future<Result<List<CourseEntity>>> call({
    String section = 'all',
    String? categoryId,
  }) {
    return _repository.getCourses(section: section, categoryId: categoryId);
  }
}
