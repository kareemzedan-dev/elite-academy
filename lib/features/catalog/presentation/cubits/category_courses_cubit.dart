import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/network/token_storage.dart';
import 'package:elite_academy/core/utils/pull_to_refresh.dart';
import 'package:elite_academy/features/catalog/domain/entities/course_entity.dart';
import 'package:elite_academy/features/catalog/domain/usecases/get_courses_usecase.dart';
import 'package:elite_academy/features/catalog/presentation/cubits/category_courses_state.dart';
import 'package:elite_academy/features/favorites/domain/usecases/add_favorite_usecase.dart';
import 'package:elite_academy/features/favorites/domain/usecases/get_favorites_usecase.dart';
import 'package:elite_academy/features/favorites/domain/usecases/remove_favorite_usecase.dart';
import 'package:elite_academy/features/home/domain/entities/category_item.dart';
import 'package:elite_academy/features/home/domain/entities/course_card_data.dart';

class CategoryCoursesCubit extends Cubit<CategoryCoursesState> {
  CategoryCoursesCubit({
    required CategoryItem category,
    required GetCoursesUseCase getCoursesUseCase,
    required GetFavoritesUseCase getFavoritesUseCase,
    required AddFavoriteUseCase addFavoriteUseCase,
    required RemoveFavoriteUseCase removeFavoriteUseCase,
    required TokenStorage tokenStorage,
    String initialQuery = '',
  })  : _getCoursesUseCase = getCoursesUseCase,
        _getFavoritesUseCase = getFavoritesUseCase,
        _addFavoriteUseCase = addFavoriteUseCase,
        _removeFavoriteUseCase = removeFavoriteUseCase,
        _tokenStorage = tokenStorage,
        super(
          CategoryCoursesState(
            category: category,
            courses: const [],
            query: initialQuery,
            status: CategoryCoursesStatus.loading,
          ),
        ) {
    searchController = TextEditingController(text: initialQuery);
    searchController.addListener(_onText);
    load();
  }

  final GetCoursesUseCase _getCoursesUseCase;
  final GetFavoritesUseCase _getFavoritesUseCase;
  final AddFavoriteUseCase _addFavoriteUseCase;
  final RemoveFavoriteUseCase _removeFavoriteUseCase;
  final TokenStorage _tokenStorage;
  late final TextEditingController searchController;

  Set<String> _favoriteIds = {};
  bool _refreshing = false;

  bool get _canUseStudentApis =>
      _tokenStorage.hasToken && !_tokenStorage.isGuest;

  Future<void> load() async {
    emit(state.copyWith(status: CategoryCoursesStatus.loading, clearFailure: true));
    await _fetchCourses(silent: false);
  }

  Future<void> refresh() {
    return runPullToRefresh(
      screen: 'CategoryCourses',
      isBusy: () => _refreshing,
      setBusy: (busy) => _refreshing = busy,
      action: () => _fetchCourses(silent: true),
    );
  }

  Future<bool> _fetchCourses({required bool silent}) async {
    if (_canUseStudentApis) {
      final favoritesResult = await _getFavoritesUseCase();
      _favoriteIds = favoritesResult.fold(
        onFailure: (_) => _favoriteIds,
        onSuccess: (items) =>
            items.map((e) => e.id).where((id) => id.isNotEmpty).toSet(),
      );
    }

    final categoryId = state.category.id;
    final result = await _getCoursesUseCase(
      section: 'all',
      categoryId: categoryId.isEmpty ? null : categoryId,
    );

    return result.fold(
      onFailure: (failure) {
        if (silent) {
          debugPrint('[PullToRefresh][CategoryCourses] failed: $failure');
          return false;
        }
        emit(
          state.copyWith(
            status: CategoryCoursesStatus.error,
            failure: failure,
            courses: const [],
          ),
        );
        return false;
      },
      onSuccess: (items) {
        final courses = items.map(_mapCourse).toList();
        emit(
          state.copyWith(
            status: courses.isEmpty
                ? CategoryCoursesStatus.empty
                : CategoryCoursesStatus.loaded,
            courses: courses,
            clearFailure: true,
          ),
        );
        return true;
      },
    );
  }

  Future<void> toggleFavorite(CourseCardData course) async {
    if (!_canUseStudentApis) return;
    final id = course.id?.trim() ?? '';
    if (id.isEmpty) return;

    final wasFavorite = _favoriteIds.contains(id) || course.isFavorite;
    _setFavoriteLocally(id, !wasFavorite);

    final result = wasFavorite
        ? await _removeFavoriteUseCase(id)
        : await _addFavoriteUseCase(id);

    result.fold(
      onFailure: (_) => _setFavoriteLocally(id, wasFavorite),
      onSuccess: (_) {},
    );
  }

  void _setFavoriteLocally(String id, bool isFavorite) {
    if (isFavorite) {
      _favoriteIds.add(id);
    } else {
      _favoriteIds.remove(id);
    }
    emit(
      state.copyWith(
        courses: state.courses
            .map(
              (c) => c.copyWith(
                isFavorite: c.id != null && _favoriteIds.contains(c.id),
              ),
            )
            .toList(),
      ),
    );
  }

  CourseCardData _mapCourse(CourseEntity entity) {
    return CourseCardData(
      id: entity.id,
      titleKey: entity.title,
      imageAsset: entity.thumbnailUrl?.trim() ?? '',
      rating: entity.ratingAvg,
      reviews: entity.ratingCount.toDouble(),
      price: entity.price.toStringAsFixed(2),
      isBestSeller: entity.isFeatured,
      categoryId: entity.categoryId,
      isFavorite: _favoriteIds.contains(entity.id),
    );
  }

  void updateQuery(String value) {
    if (state.query == value) return;
    emit(state.copyWith(query: value));
  }

  void _onText() => updateQuery(searchController.text);

  @override
  Future<void> close() {
    searchController.removeListener(_onText);
    searchController.dispose();
    return super.close();
  }
}
