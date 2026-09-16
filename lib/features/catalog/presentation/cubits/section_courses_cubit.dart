import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/network/token_storage.dart';
import 'package:elite_academy/core/utils/pull_to_refresh.dart';
import 'package:elite_academy/features/catalog/domain/entities/course_entity.dart';
import 'package:elite_academy/features/catalog/domain/usecases/get_courses_usecase.dart';
import 'package:elite_academy/features/catalog/presentation/cubits/section_courses_state.dart';
import 'package:elite_academy/features/favorites/domain/usecases/add_favorite_usecase.dart';
import 'package:elite_academy/features/favorites/domain/usecases/get_favorites_usecase.dart';
import 'package:elite_academy/features/favorites/domain/usecases/remove_favorite_usecase.dart';
import 'package:elite_academy/features/home/domain/entities/course_card_data.dart';
import 'package:elite_academy/features/learning/domain/entities/course_enrollment_lookup.dart';
import 'package:elite_academy/features/learning/domain/usecases/get_enrollments_usecase.dart';

class SectionCoursesCubit extends Cubit<SectionCoursesState> {
  SectionCoursesCubit({
    required String section,
    required String titleKey,
    required GetCoursesUseCase getCoursesUseCase,
    required GetFavoritesUseCase getFavoritesUseCase,
    required AddFavoriteUseCase addFavoriteUseCase,
    required RemoveFavoriteUseCase removeFavoriteUseCase,
    required TokenStorage tokenStorage,
    GetEnrollmentsUseCase? getEnrollmentsUseCase,
    String initialQuery = '',
  })  : _getCoursesUseCase = getCoursesUseCase,
        _getFavoritesUseCase = getFavoritesUseCase,
        _addFavoriteUseCase = addFavoriteUseCase,
        _removeFavoriteUseCase = removeFavoriteUseCase,
        _getEnrollmentsUseCase = getEnrollmentsUseCase,
        _tokenStorage = tokenStorage,
        super(
          SectionCoursesState(
            section: section,
            titleKey: titleKey,
            courses: const [],
            query: initialQuery,
            status: SectionCoursesStatus.loading,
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
  final GetEnrollmentsUseCase? _getEnrollmentsUseCase;
  final TokenStorage _tokenStorage;
  late final TextEditingController searchController;

  Set<String> _favoriteIds = {};
  CourseEnrollmentLookup _enrollmentLookup = CourseEnrollmentLookup.empty();
  bool _refreshing = false;

  bool get _canUseStudentApis =>
      _tokenStorage.hasToken && !_tokenStorage.isGuest;

  Future<void> load() async {
    emit(state.copyWith(status: SectionCoursesStatus.loading, clearFailure: true));
    await _fetchCourses(silent: false);
  }

  Future<void> refresh() {
    return runPullToRefresh(
      screen: 'SectionCourses',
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
      final enrollmentsUseCase = _getEnrollmentsUseCase;
      if (enrollmentsUseCase != null) {
        final enrollmentsResult = await enrollmentsUseCase();
        _enrollmentLookup = enrollmentsResult.fold(
          onFailure: (_) => _enrollmentLookup,
          onSuccess: CourseEnrollmentLookup.fromEnrollments,
        );
      }
    } else {
      _enrollmentLookup = CourseEnrollmentLookup.empty();
    }

    final result = await _getCoursesUseCase(section: state.section);

    return result.fold(
      onFailure: (failure) {
        if (silent) {
          debugPrint('[PullToRefresh][SectionCourses] failed: $failure');
          return false;
        }
        emit(
          state.copyWith(
            status: SectionCoursesStatus.error,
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
                ? SectionCoursesStatus.empty
                : SectionCoursesStatus.loaded,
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
    final match = _enrollmentLookup.find(entity.id);
    final course = CourseCardData(
      id: entity.id,
      titleKey: entity.title,
      imageAsset: entity.thumbnailUrl?.trim() ?? '',
      rating: entity.ratingAvg,
      reviews: entity.ratingCount.toDouble(),
      price: entity.price.toStringAsFixed(2),
      isBestSeller: entity.isFeatured,
      categoryId: entity.categoryId,
      isFavorite: _favoriteIds.contains(entity.id),
      isEnrolled: match != null,
      isCompleted: match?.isCompleted ?? false,
      enrollmentId: match?.enrollmentId,
    );
    debugPrint('[CourseEnrollmentUI] courseId=${course.id}');
    debugPrint('[CourseEnrollmentUI] enrolled=${course.isEnrolled}');
    debugPrint('[CourseEnrollmentUI] completed=${course.isCompleted}');
    debugPrint('[CourseEnrollmentUI] CTA=${course.debugCtaLabel}');
    return course;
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
