import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/catalog/domain/entities/course_entity.dart';

abstract class FavoritesRepository {
  Future<Result<List<CourseEntity>>> getFavorites();
  Future<Result<void>> addFavorite(String courseId);
  Future<Result<void>> removeFavorite(String courseId);
}
