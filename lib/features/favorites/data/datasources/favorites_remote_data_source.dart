import 'package:elite_academy/features/catalog/data/models/course_model.dart';

abstract class FavoritesRemoteDataSource {
  Future<List<CourseModel>> getFavorites();
  Future<void> addFavorite(String courseId);
  Future<void> removeFavorite(String courseId);
}
