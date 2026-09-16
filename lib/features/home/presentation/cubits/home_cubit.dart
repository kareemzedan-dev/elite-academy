import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/network/token_storage.dart';
import 'package:elite_academy/features/catalog/domain/category_icon_resolver.dart';
import 'package:elite_academy/features/catalog/domain/entities/banner_entity.dart';
import 'package:elite_academy/features/catalog/domain/entities/category_entity.dart';
import 'package:elite_academy/features/catalog/domain/entities/course_entity.dart';
import 'package:elite_academy/features/catalog/domain/usecases/get_banners_usecase.dart';
import 'package:elite_academy/features/catalog/domain/usecases/get_categories_usecase.dart';
import 'package:elite_academy/features/catalog/domain/usecases/get_courses_usecase.dart';
import 'package:elite_academy/features/favorites/domain/usecases/add_favorite_usecase.dart';
import 'package:elite_academy/features/favorites/domain/usecases/get_favorites_usecase.dart';
import 'package:elite_academy/features/favorites/domain/usecases/remove_favorite_usecase.dart';
import 'package:elite_academy/features/home/domain/entities/category_item.dart';
import 'package:elite_academy/features/home/domain/entities/continue_course.dart';
import 'package:elite_academy/features/home/domain/entities/course_card_data.dart';
import 'package:elite_academy/features/home/presentation/cubits/home_state.dart';
import 'package:elite_academy/features/learning/domain/entities/course_enrollment_lookup.dart';
import 'package:elite_academy/features/learning/domain/entities/enrollment_entity.dart';
import 'package:elite_academy/features/learning/domain/usecases/get_enrollments_usecase.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    required GetCategoriesUseCase getCategoriesUseCase,
    required GetCoursesUseCase getCoursesUseCase,
    required GetEnrollmentsUseCase getEnrollmentsUseCase,
    required GetBannersUseCase getBannersUseCase,
    required GetFavoritesUseCase getFavoritesUseCase,
    required AddFavoriteUseCase addFavoriteUseCase,
    required RemoveFavoriteUseCase removeFavoriteUseCase,
    required TokenStorage tokenStorage,
  })  : _getCategoriesUseCase = getCategoriesUseCase,
        _getCoursesUseCase = getCoursesUseCase,
        _getEnrollmentsUseCase = getEnrollmentsUseCase,
        _getBannersUseCase = getBannersUseCase,
        _getFavoritesUseCase = getFavoritesUseCase,
        _addFavoriteUseCase = addFavoriteUseCase,
        _removeFavoriteUseCase = removeFavoriteUseCase,
        _tokenStorage = tokenStorage,
        super(const HomeState()) {
    load();
  }

  final GetCategoriesUseCase _getCategoriesUseCase;
  final GetCoursesUseCase _getCoursesUseCase;
  final GetEnrollmentsUseCase _getEnrollmentsUseCase;
  final GetBannersUseCase _getBannersUseCase;
  final GetFavoritesUseCase _getFavoritesUseCase;
  final AddFavoriteUseCase _addFavoriteUseCase;
  final RemoveFavoriteUseCase _removeFavoriteUseCase;
  final TokenStorage _tokenStorage;

  Set<String> _favoriteIds = {};
  CourseEnrollmentLookup _enrollmentLookup = CourseEnrollmentLookup.empty();
  bool _isRefreshing = false;

  CourseEnrollmentMatch? matchForCourse(String? courseId) =>
      _enrollmentLookup.find(courseId);

  bool get _canUseStudentApis =>
      _tokenStorage.hasToken && !_tokenStorage.isGuest;

  static const _accentPalette = <Color>[
    Color(0xFF7A5C9E),
    Color(0xFFD8667A),
    Color(0xFF328078),
    Color(0xFFD08A32),
    Color(0xFF5B8DEF),
    Color(0xFF4CAF7A),
  ];

  Future<void> load() => _loadHome(silent: false);

  /// Pull-to-refresh: refetch without replacing the screen with shimmer.
  Future<void> refresh() => _loadHome(silent: true);

  Future<void> _loadHome({required bool silent}) async {
    if (silent) {
      if (_isRefreshing) {
        debugPrint('[PullToRefresh][Home] skipped — already running');
        return;
      }
      _isRefreshing = true;
      debugPrint('[PullToRefresh][Home] started');
    } else {
      emit(state.copyWith(isLoading: true));
    }

    try {
      final bannersFuture = _getBannersUseCase();
      final categoriesFuture = _getCategoriesUseCase();
      final featuredFuture = _getCoursesUseCase(section: 'featured');
      final recommendedFuture = _getCoursesUseCase(section: 'recommended');
      final bannersResult = await bannersFuture;
      final categoriesResult = await categoriesFuture;
      final featuredResult = await featuredFuture;
      final recommendedResult = await recommendedFuture;

      final catalogFailed = bannersResult.isFailure &&
          categoriesResult.isFailure &&
          featuredResult.isFailure &&
          recommendedResult.isFailure;

      // Guest/public home: catalog only — never hit student enrollments/favorites.
      if (!_canUseStudentApis) {
        if (!silent) {
          _favoriteIds = {};
          _enrollmentLookup = CourseEnrollmentLookup.empty();
        }
        final banners = bannersResult.fold(
          onFailure: (_) => silent ? state.banners : const <BannerEntity>[],
          onSuccess: (items) {
            final sorted = List<BannerEntity>.from(items)
              ..sort((a, b) => a.order.compareTo(b.order));
            return sorted;
          },
        );
        final categories = categoriesResult.fold(
          onFailure: (_) => silent ? state.categories : const <CategoryItem>[],
          onSuccess: (items) => items.take(4).map(_mapCategory).toList(),
        );
        final featured = featuredResult.fold(
          onFailure: (_) => silent
              ? _applyEnrollment(state.featuredCourses)
              : const <CourseCardData>[],
          onSuccess: (items) => items.map(_mapCourse).toList(),
        );
        final recommended = recommendedResult.fold(
          onFailure: (_) => silent
              ? _applyEnrollment(state.recommendedCourses)
              : const <CourseCardData>[],
          onSuccess: (items) => items.map(_mapCourse).toList(),
        );

        if (silent && catalogFailed) {
          debugPrint('[PullToRefresh][Home] failed: catalog requests failed');
          return;
        }

        emit(
          state.copyWith(
            banners: banners,
            bannerIndex: silent ? state.bannerIndex : 0,
            categories: categories,
            featuredCourses: featured,
            recommendedCourses: recommended,
            clearContinueCourse: !silent,
            isLoading: false,
          ),
        );
        if (silent) debugPrint('[PullToRefresh][Home] success');
        return;
      }

      final enrollmentsFuture = _getEnrollmentsUseCase();
      final favoritesFuture = _getFavoritesUseCase();
      final enrollmentsResult = await enrollmentsFuture;
      final favoritesResult = await favoritesFuture;

      _favoriteIds = favoritesResult.fold(
        onFailure: (_) => silent ? _favoriteIds : <String>{},
        onSuccess: (items) =>
            items.map((e) => e.id).where((id) => id.isNotEmpty).toSet(),
      );
      _enrollmentLookup = enrollmentsResult.fold(
        onFailure: (_) =>
            silent ? _enrollmentLookup : CourseEnrollmentLookup.empty(),
        onSuccess: CourseEnrollmentLookup.fromEnrollments,
      );

      final banners = bannersResult.fold(
        onFailure: (_) => silent ? state.banners : const <BannerEntity>[],
        onSuccess: (items) {
          final sorted = List<BannerEntity>.from(items)
            ..sort((a, b) => a.order.compareTo(b.order));
          return sorted;
        },
      );
      final categories = categoriesResult.fold(
        onFailure: (_) => silent ? state.categories : const <CategoryItem>[],
        onSuccess: (items) => items.take(4).map(_mapCategory).toList(),
      );
      final featured = featuredResult.fold(
        onFailure: (_) => silent
            ? _applyEnrollment(state.featuredCourses)
            : const <CourseCardData>[],
        onSuccess: (items) => items.map(_mapCourse).toList(),
      );
      final recommended = recommendedResult.fold(
        onFailure: (_) => silent
            ? _applyEnrollment(state.recommendedCourses)
            : const <CourseCardData>[],
        onSuccess: (items) => items.map(_mapCourse).toList(),
      );
      final continueCourse = enrollmentsResult.fold(
        onFailure: (_) => silent ? state.continueCourse : null,
        onSuccess: _mapContinueCourse,
      );

      if (silent &&
          catalogFailed &&
          enrollmentsResult.isFailure &&
          favoritesResult.isFailure) {
        debugPrint('[PullToRefresh][Home] failed: all home requests failed');
        return;
      }

      emit(
        state.copyWith(
          banners: banners,
          bannerIndex: silent ? state.bannerIndex : 0,
          categories: categories,
          featuredCourses: featured,
          recommendedCourses: recommended,
          continueCourse: continueCourse,
          clearContinueCourse: enrollmentsResult.isSuccess &&
              continueCourse == null,
          isLoading: false,
        ),
      );
      if (silent) debugPrint('[PullToRefresh][Home] success');
    } catch (e) {
      if (silent) {
        debugPrint('[PullToRefresh][Home] failed: $e');
      } else if (!isClosed) {
        emit(state.copyWith(isLoading: false));
      }
    } finally {
      if (silent) _isRefreshing = false;
    }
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
        featuredCourses: _mapFavoriteFlags(state.featuredCourses),
        recommendedCourses: _mapFavoriteFlags(state.recommendedCourses),
      ),
    );
  }

  List<CourseCardData> _mapFavoriteFlags(List<CourseCardData> courses) {
    return courses
        .map(
          (c) => c.copyWith(
            isFavorite: c.id != null && _favoriteIds.contains(c.id),
          ),
        )
        .toList();
  }

  ContinueCourse? _mapContinueCourse(List<EnrollmentEntity> enrollments) {
    final inProgress = enrollments
        .where((e) => e.status == EnrollmentStatus.active)
        .toList();
    if (inProgress.isEmpty) return null;

    inProgress.sort((a, b) {
      final aDate = a.progress.lastActivityAt ?? a.enrolledAt;
      final bDate = b.progress.lastActivityAt ?? b.enrolledAt;
      return bDate.compareTo(aDate);
    });

    final enrollment = inProgress.first;
    return ContinueCourse(
      enrollmentId: enrollment.id,
      courseId: enrollment.courseId,
      titleKey: enrollment.courseTitle.isNotEmpty
          ? enrollment.courseTitle
          : enrollment.courseId,
      instructorKey: '',
      imageAsset: enrollment.courseThumbnailUrl?.trim() ?? '',
      progress: enrollment.progress.percent / 100,
      completedLectures: enrollment.progress.lessonsCompletedCount,
      totalLectures: enrollment.progress.totalLessons,
    );
  }

  CategoryItem _mapCategory(CategoryEntity entity) {
    final index = entity.order % _accentPalette.length;
    debugPrint(
      '[CategoryIconDebug] HomeCubit entity '
      'id=${entity.id} icon=${entity.icon} iconType=${entity.iconType}',
    );

    final resolved = CategoryIconResolver.resolve(
      categoryId: entity.id,
      rawIcon: entity.icon,
      iconType: entity.iconType,
    );

    final item = CategoryItem(
      id: entity.id,
      name: entity.arabicName,
      nameEn: entity.nameEn,
      courseCount: entity.courseCount,
      accentColor: _accentPalette[index],
      iconUrl: resolved.iconUrl,
      iconData: resolved.iconData,
    );

    debugPrint(
      '[CategoryIconDebug] HomeCubit CategoryItem '
      'id=${item.id} iconUrl=${item.iconUrl} iconData=${item.iconData}',
    );
    return item;
  }

  CourseCardData _mapCourse(CourseEntity entity) {
    return _withEnrollment(
      CourseCardData(
        id: entity.id,
        titleKey: entity.title,
        imageAsset: entity.thumbnailUrl?.trim() ?? '',
        rating: entity.ratingAvg,
        reviews: entity.ratingCount.toDouble(),
        price: entity.price.toStringAsFixed(2),
        isBestSeller: entity.isFeatured,
        categoryId: entity.categoryId,
        isFavorite: _favoriteIds.contains(entity.id),
      ),
    );
  }

  List<CourseCardData> _applyEnrollment(List<CourseCardData> courses) {
    return courses.map(_withEnrollment).toList();
  }

  CourseCardData _withEnrollment(CourseCardData course) {
    final match = _enrollmentLookup.find(course.id);
    final mapped = course.copyWith(
      isEnrolled: match != null,
      isCompleted: match?.isCompleted ?? false,
      enrollmentId: match?.enrollmentId,
      clearEnrollmentId: match == null,
    );
    debugPrint('[CourseEnrollmentUI] courseId=${mapped.id}');
    debugPrint('[CourseEnrollmentUI] enrolled=${mapped.isEnrolled}');
    debugPrint('[CourseEnrollmentUI] completed=${mapped.isCompleted}');
    debugPrint('[CourseEnrollmentUI] CTA=${mapped.debugCtaLabel}');
    return mapped;
  }

  void updateSearch(String value) {
    if (state.searchQuery == value) return;
    emit(state.copyWith(searchQuery: value));
  }

  void onBannerChanged(int index) {
    if (state.bannerIndex == index) return;
    emit(state.copyWith(bannerIndex: index));
  }
}
