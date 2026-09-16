import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/network/token_storage.dart';
import 'package:elite_academy/core/utils/pull_to_refresh.dart';
import 'package:elite_academy/features/catalog/domain/entities/course_reviews_entity.dart';
import 'package:elite_academy/features/catalog/domain/usecases/get_course_by_id_usecase.dart';
import 'package:elite_academy/features/catalog/domain/usecases/get_course_reviews_usecase.dart';
import 'package:elite_academy/features/course_details/data/mappers/course_details_mapper.dart';
import 'package:elite_academy/features/course_details/domain/entities/course_details_data.dart';
import 'package:elite_academy/features/favorites/domain/usecases/add_favorite_usecase.dart';
import 'package:elite_academy/features/favorites/domain/usecases/get_favorites_usecase.dart';
import 'package:elite_academy/features/favorites/domain/usecases/remove_favorite_usecase.dart';
import 'package:elite_academy/features/learning/domain/entities/course_enrollment_lookup.dart';
import 'package:elite_academy/features/learning/domain/usecases/get_enrollments_usecase.dart';

enum CourseDetailsStatus { initial, loading, loaded, empty, error }

class CourseDetailsState extends Equatable {
  const CourseDetailsState({
    this.status = CourseDetailsStatus.initial,
    this.data,
    this.failure,
    this.tab = CourseDetailsTab.about,
    this.expandedSectionIds = const {},
    this.isFavorite = false,
    this.enrollment,
  });

  final CourseDetailsStatus status;
  final CourseDetailsData? data;
  final Failure? failure;
  final CourseDetailsTab tab;
  final Set<String> expandedSectionIds;
  final bool isFavorite;
  final CourseEnrollmentMatch? enrollment;

  bool isSectionExpanded(String id) => expandedSectionIds.contains(id);

  CourseDetailsState copyWith({
    CourseDetailsStatus? status,
    CourseDetailsData? data,
    Failure? failure,
    bool clearFailure = false,
    CourseDetailsTab? tab,
    Set<String>? expandedSectionIds,
    bool? isFavorite,
    CourseEnrollmentMatch? enrollment,
    bool clearEnrollment = false,
  }) {
    return CourseDetailsState(
      status: status ?? this.status,
      data: data ?? this.data,
      failure: clearFailure ? null : (failure ?? this.failure),
      tab: tab ?? this.tab,
      expandedSectionIds: expandedSectionIds ?? this.expandedSectionIds,
      isFavorite: isFavorite ?? this.isFavorite,
      enrollment: clearEnrollment ? null : (enrollment ?? this.enrollment),
    );
  }

  @override
  List<Object?> get props =>
      [status, data, failure, tab, expandedSectionIds, isFavorite, enrollment];
}

class CourseDetailsCubit extends Cubit<CourseDetailsState> {
  CourseDetailsCubit({
    required GetCourseByIdUseCase getCourseByIdUseCase,
    required GetCourseReviewsUseCase getCourseReviewsUseCase,
    required GetFavoritesUseCase getFavoritesUseCase,
    required AddFavoriteUseCase addFavoriteUseCase,
    required RemoveFavoriteUseCase removeFavoriteUseCase,
    required GetEnrollmentsUseCase getEnrollmentsUseCase,
    required TokenStorage tokenStorage,
    required this.courseId,
    CourseDetailsData? initialData,
  })  : _getCourseByIdUseCase = getCourseByIdUseCase,
        _getCourseReviewsUseCase = getCourseReviewsUseCase,
        _getFavoritesUseCase = getFavoritesUseCase,
        _addFavoriteUseCase = addFavoriteUseCase,
        _removeFavoriteUseCase = removeFavoriteUseCase,
        _getEnrollmentsUseCase = getEnrollmentsUseCase,
        _tokenStorage = tokenStorage,
        super(
          initialData == null
              ? const CourseDetailsState(status: CourseDetailsStatus.initial)
              : CourseDetailsState(
                  status: CourseDetailsStatus.loaded,
                  data: initialData,
                  expandedSectionIds: initialData.sections.isEmpty
                      ? const {}
                      : {initialData.sections.first.id},
                ),
        ) {
    if (initialData == null) {
      load();
    } else {
      _syncFavoriteFlag();
      _syncEnrollment();
    }
  }

  final GetCourseByIdUseCase _getCourseByIdUseCase;
  final GetCourseReviewsUseCase _getCourseReviewsUseCase;
  final GetFavoritesUseCase _getFavoritesUseCase;
  final AddFavoriteUseCase _addFavoriteUseCase;
  final RemoveFavoriteUseCase _removeFavoriteUseCase;
  final GetEnrollmentsUseCase _getEnrollmentsUseCase;
  final TokenStorage _tokenStorage;
  final String courseId;
  bool _refreshing = false;

  bool get _canUseStudentApis =>
      _tokenStorage.hasToken && !_tokenStorage.isGuest;

  Future<void> load() async {
    if (courseId.isEmpty) {
      emit(
        state.copyWith(
          status: CourseDetailsStatus.empty,
          clearFailure: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: CourseDetailsStatus.loading,
        clearFailure: true,
      ),
    );

    await _fetchCourse(silent: false);
  }

  Future<void> refresh() {
    return runPullToRefresh(
      screen: 'CourseDetails',
      isBusy: () => _refreshing,
      setBusy: (busy) => _refreshing = busy,
      action: () => _fetchCourse(silent: true),
    );
  }

  Future<bool> _fetchCourse({required bool silent}) async {
    final courseResult = await _getCourseByIdUseCase(courseId);
    if (courseResult.isFailure) {
      final failure = courseResult.failureOrNull;
      if (silent) {
        debugPrint('[PullToRefresh][CourseDetails] failed: $failure');
        return false;
      }
      emit(
        state.copyWith(
          status: CourseDetailsStatus.error,
          failure: failure,
        ),
      );
      return false;
    }

    final course = courseResult.dataOrNull!;
    final reviewsResult = await _getCourseReviewsUseCase(courseId);
    final reviews = reviewsResult.fold(
      onFailure: (_) => const CourseReviewsEntity(
        items: [],
        histogram: {1: 0, 2: 0, 3: 0, 4: 0, 5: 0},
      ),
      onSuccess: (data) => data,
    );

    final data = mapCourseDetails(course: course, reviews: reviews);
    final favoriteIds = await _loadFavoriteIds();
    final enrollment = await _loadEnrollment(course.id);
    if (isClosed) return false;
    debugPrint('[CourseEnrollmentUI] courseId=${course.id}');
    debugPrint('[CourseEnrollmentUI] enrolled=${enrollment != null}');
    debugPrint(
      '[CourseEnrollmentUI] completed=${enrollment?.isCompleted ?? false}',
    );
    debugPrint(
      '[CourseEnrollmentUI] CTA=${enrollment?.debugCtaLabel ?? 'Buy'}',
    );
    emit(
      state.copyWith(
        status: CourseDetailsStatus.loaded,
        data: data,
        expandedSectionIds: silent
            ? state.expandedSectionIds
            : (data.sections.isEmpty
                ? const {}
                : {data.sections.first.id}),
        isFavorite: favoriteIds.contains(courseId) ||
            favoriteIds.contains(course.id),
        enrollment: enrollment,
        clearEnrollment: enrollment == null,
        clearFailure: true,
      ),
    );
    return true;
  }

  Future<CourseEnrollmentMatch?> _loadEnrollment(String resolvedCourseId) async {
    if (!_canUseStudentApis) return null;
    final result = await _getEnrollmentsUseCase();
    return result.fold(
      onFailure: (_) => null,
      onSuccess: (enrollments) {
        final lookup = CourseEnrollmentLookup.fromEnrollments(enrollments);
        return lookup.find(resolvedCourseId) ?? lookup.find(courseId);
      },
    );
  }

  Future<void> _syncEnrollment() async {
    final enrollment = await _loadEnrollment(courseId);
    if (isClosed) return;
    emit(
      state.copyWith(
        enrollment: enrollment,
        clearEnrollment: enrollment == null,
      ),
    );
  }

  Future<void> _syncFavoriteFlag() async {
    if (courseId.isEmpty || !_canUseStudentApis) return;
    final favoriteIds = await _loadFavoriteIds();
    if (isClosed) return;
    emit(state.copyWith(isFavorite: favoriteIds.contains(courseId)));
  }

  Future<Set<String>> _loadFavoriteIds() async {
    if (!_canUseStudentApis) return <String>{};
    final result = await _getFavoritesUseCase();
    return result.fold(
      onFailure: (_) => <String>{},
      onSuccess: (items) =>
          items.map((e) => e.id).where((id) => id.isNotEmpty).toSet(),
    );
  }

  void selectTab(CourseDetailsTab value) {
    if (state.tab == value) return;
    emit(state.copyWith(tab: value));
  }

  void toggleSection(String id) {
    final next = Set<String>.from(state.expandedSectionIds);
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    emit(state.copyWith(expandedSectionIds: next));
  }

  Future<void> toggleFavorite() async {
    if (courseId.isEmpty || !_canUseStudentApis) return;
    final wasFavorite = state.isFavorite;
    emit(state.copyWith(isFavorite: !wasFavorite));

    final result = wasFavorite
        ? await _removeFavoriteUseCase(courseId)
        : await _addFavoriteUseCase(courseId);

    result.fold(
      onFailure: (_) {
        if (!isClosed) emit(state.copyWith(isFavorite: wasFavorite));
      },
      onSuccess: (_) {},
    );
  }
}
