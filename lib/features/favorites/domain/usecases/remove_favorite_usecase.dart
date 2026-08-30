import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/favorites/domain/repositories/favorites_repository.dart';

class RemoveFavoriteUseCase {
  RemoveFavoriteUseCase(this._repository);

  final FavoritesRepository _repository;

  Future<Result<void>> call(String courseId) =>
      _repository.removeFavorite(courseId);
}
