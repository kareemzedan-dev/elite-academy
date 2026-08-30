import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/catalog/domain/entities/course_detail_entity.dart';
import 'package:elite_academy/features/catalog/domain/repositories/catalog_repository.dart';

class GetCourseByIdUseCase {
  GetCourseByIdUseCase(this._repository);

  final CatalogRepository _repository;

  Future<Result<CourseDetailEntity>> call(String id) {
    return _repository.getCourseById(id);
  }
}
