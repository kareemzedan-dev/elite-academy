import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/utils/pull_to_refresh.dart';
import 'package:elite_academy/features/catalog/domain/entities/course_entity.dart';
import 'package:elite_academy/features/favorites/domain/usecases/get_favorites_usecase.dart';
import 'package:elite_academy/features/favorites/domain/usecases/remove_favorite_usecase.dart';
import 'package:elite_academy/features/home/domain/entities/course_card_data.dart';

sealed class FavoritesState extends Equatable {
  const FavoritesState();
}

final class FavoritesInitial extends FavoritesState {
  const FavoritesInitial();

  @override
  List<Object?> get props => [];
}

final class FavoritesLoading extends FavoritesState {
  const FavoritesLoading();

  @override
  List<Object?> get props => [];
}

final class FavoritesLoaded extends FavoritesState {
  const FavoritesLoaded({
    required this.courses,
    this.query = '',
    this.removingIds = const {},
  });

  final List<CourseCardData> courses;
  final String query;
  final Set<String> removingIds;

  bool get isEmpty => courses.isEmpty;

  FavoritesLoaded copyWith({
    List<CourseCardData>? courses,
    String? query,
    Set<String>? removingIds,
  }) {
    return FavoritesLoaded(
      courses: courses ?? this.courses,
      query: query ?? this.query,
      removingIds: removingIds ?? this.removingIds,
    );
  }

  @override
  List<Object?> get props => [courses, query, removingIds];
}

final class FavoritesEmpty extends FavoritesState {
  const FavoritesEmpty();

  @override
  List<Object?> get props => [];
}

final class FavoritesError extends FavoritesState {
  const FavoritesError({required this.failure});

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit({
    required GetFavoritesUseCase getFavoritesUseCase,
    required RemoveFavoriteUseCase removeFavoriteUseCase,
  })  : _getFavoritesUseCase = getFavoritesUseCase,
        _removeFavoriteUseCase = removeFavoriteUseCase,
        super(const FavoritesInitial());

  final GetFavoritesUseCase _getFavoritesUseCase;
  final RemoveFavoriteUseCase _removeFavoriteUseCase;
  bool _refreshing = false;

  Future<void> load() async {
    emit(const FavoritesLoading());
    await _fetchFavorites(silent: false);
  }

  Future<void> refresh() {
    return runPullToRefresh(
      screen: 'Favorites',
      isBusy: () => _refreshing,
      setBusy: (busy) => _refreshing = busy,
      action: () => _fetchFavorites(silent: true),
    );
  }

  Future<bool> _fetchFavorites({required bool silent}) async {
    final previous = silent && state is FavoritesLoaded
        ? state as FavoritesLoaded
        : null;
    final result = await _getFavoritesUseCase();

    return result.fold(
      onFailure: (failure) {
        if (silent) {
          debugPrint('[PullToRefresh][Favorites] failed: $failure');
          return false;
        }
        emit(FavoritesError(failure: failure));
        return false;
      },
      onSuccess: (courses) {
        if (courses.isEmpty) {
          emit(const FavoritesEmpty());
        } else {
          final cardData = courses.map(_mapCourseToCardData).toList();
          emit(FavoritesLoaded(
            courses: cardData,
            query: previous?.query ?? '',
            removingIds: previous?.removingIds ?? const {},
          ));
        }
        return true;
      },
    );
  }

  CourseCardData _mapCourseToCardData(CourseEntity course) {
    return CourseCardData(
      id: course.id,
      titleKey: course.title,
      imageAsset: course.thumbnailUrl?.trim() ?? '',
      rating: course.ratingAvg,
      reviews: course.ratingCount.toDouble(),
      price: course.price.toStringAsFixed(2),
      isFavorite: true,
      isBestSeller: course.isFeatured,
      categoryId: course.categoryId,
    );
  }

  void updateQuery(String value) {
    final current = state;
    if (current is! FavoritesLoaded || current.query == value) return;
    emit(current.copyWith(query: value));
  }

  Future<void> toggleFavorite(CourseCardData course) async {
    final current = state;
    if (current is! FavoritesLoaded) return;

    final courseId = course.id;
    if (courseId == null || courseId.isEmpty) return;

    emit(current.copyWith(
      removingIds: {...current.removingIds, courseId},
    ));

    final result = await _removeFavoriteUseCase(courseId);

    result.fold(
      onFailure: (failure) {
        final latest = state;
        if (latest is FavoritesLoaded) {
          emit(latest.copyWith(
            removingIds: latest.removingIds.difference({courseId}),
          ));
        }
      },
      onSuccess: (_) {
        final latest = state;
        if (latest is FavoritesLoaded) {
          final updatedCourses = latest.courses
              .where((c) => c.id != courseId)
              .toList();
          final updatedRemoving = latest.removingIds.difference({courseId});

          if (updatedCourses.isEmpty) {
            emit(const FavoritesEmpty());
          } else {
            emit(latest.copyWith(
              courses: updatedCourses,
              removingIds: updatedRemoving,
            ));
          }
        }
      },
    );
  }
}
