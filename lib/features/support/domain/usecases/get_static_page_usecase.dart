import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/support/domain/entities/static_page_entity.dart';
import 'package:elite_academy/features/support/domain/repositories/support_repository.dart';

class GetStaticPageUseCase {
  GetStaticPageUseCase(this._repository);
  final SupportRepository _repository;

  Future<Result<StaticPageEntity>> call(String slug) {
    return _repository.getStaticPage(slug);
  }
}
