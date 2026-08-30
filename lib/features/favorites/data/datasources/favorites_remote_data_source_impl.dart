import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/core/network/api_constants.dart';
import 'package:elite_academy/features/catalog/data/models/course_model.dart';
import 'package:elite_academy/features/favorites/data/datasources/favorites_remote_data_source.dart';

class FavoritesRemoteDataSourceImpl implements FavoritesRemoteDataSource {
  FavoritesRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<List<CourseModel>> getFavorites() async {
    final response = await _client.get(ApiConstants.studentFavorites);
    final list = ApiClient.dataAsList(response);
    return list
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .map(_courseFromFavoriteRow)
        .whereType<CourseModel>()
        .toList();
  }

  /// Favorites API returns `{ _id, courseId: <Course|string>, ... }`.
  CourseModel? _courseFromFavoriteRow(Map<String, dynamic> row) {
    final course = row['courseId'];
    if (course is Map) {
      return CourseModel.fromJson(Map<String, dynamic>.from(course));
    }
    // Fallback if the API ever returns a bare course object.
    if (row.containsKey('title') || row.containsKey('thumbnailUrl')) {
      return CourseModel.fromJson(row);
    }
    final id = course?.toString() ?? '';
    if (id.isEmpty) return null;
    return CourseModel(
      id: id,
      title: '',
      price: 0,
      currency: 'JOD',
      ratingAvg: 0,
      ratingCount: 0,
      isFeatured: false,
      isRecommended: false,
    );
  }

  @override
  Future<void> addFavorite(String courseId) async {
    await _client.post(
      ApiConstants.studentFavorites,
      data: {'courseId': courseId},
    );
  }

  @override
  Future<void> removeFavorite(String courseId) async {
    await _client.delete(ApiConstants.studentUnfavorite(courseId));
  }
}
