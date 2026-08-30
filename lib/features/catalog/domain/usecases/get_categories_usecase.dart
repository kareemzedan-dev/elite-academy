import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/catalog/domain/entities/category_entity.dart';
import 'package:elite_academy/features/catalog/domain/repositories/catalog_repository.dart';

class GetCategoriesUseCase {
  GetCategoriesUseCase(this._repository);

  final CatalogRepository _repository;

  Future<Result<List<CategoryEntity>>> call() {
    return _repository.getCategories();
  }
}
