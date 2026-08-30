import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/features/catalog/domain/entities/course_entity.dart';
import 'package:elite_academy/features/favorites/data/datasources/favorites_remote_data_source.dart';
import 'package:elite_academy/features/favorites/domain/repositories/favorites_repository.dart';

class FavoritesRepositoryImpl implements FavoritesRepository {
  FavoritesRepositoryImpl({required FavoritesRemoteDataSource remote})
      : _remote = remote;

  final FavoritesRemoteDataSource _remote;

  @override
  Future<Result<List<CourseEntity>>> getFavorites() async {
    try {
      final favorites = await _remote.getFavorites();
      return Success(favorites);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<void>> addFavorite(String courseId) async {
    try {
      await _remote.addFavorite(courseId);
      return const Success(null);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<void>> removeFavorite(String courseId) async {
    try {
      await _remote.removeFavorite(courseId);
      return const Success(null);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }
}
