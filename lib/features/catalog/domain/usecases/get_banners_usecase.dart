import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/catalog/domain/entities/banner_entity.dart';
import 'package:elite_academy/features/catalog/domain/repositories/catalog_repository.dart';

class GetBannersUseCase {
  GetBannersUseCase(this._repository);

  final CatalogRepository _repository;

  Future<Result<List<BannerEntity>>> call() {
    return _repository.getBanners();
  }
}
