import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/utils/mongo_id.dart';
import 'package:elite_academy/core/utils/pull_to_refresh.dart';
import 'package:elite_academy/features/course_home/domain/entities/course_home_data.dart';
import 'package:elite_academy/features/course_home/domain/mappers/enrollment_to_course_home_mapper.dart';
import 'package:elite_academy/features/learning/domain/entities/enrollment_entity.dart';
import 'package:elite_academy/features/learning/domain/usecases/get_enrollment_detail_usecase.dart';
import 'package:elite_academy/features/learning/domain/usecases/get_enrollments_usecase.dart';

sealed class CourseHomeState extends Equatable {
  const CourseHomeState();
}

final class CourseHomeLoading extends CourseHomeState {
  const CourseHomeLoading();

  @override
  List<Object?> get props => [];
}

final class CourseHomeLoaded extends CourseHomeState {
  const CourseHomeLoaded({
    required this.data,
    this.tab = CourseHomeTab.content,
    this.expandedIds = const {},
    this.userRating = 0,
  });

  final CourseHomeData data;
  final CourseHomeTab tab;
  final Set<String> expandedIds;
  final double userRating;

  bool isExpanded(String sectionId) => expandedIds.contains(sectionId);

  CourseHomeLoaded copyWith({
    CourseHomeData? data,
    CourseHomeTab? tab,
    Set<String>? expandedIds,
    double? userRating,
  }) {
    return CourseHomeLoaded(
      data: data ?? this.data,
      tab: tab ?? this.tab,
      expandedIds: expandedIds ?? this.expandedIds,
      userRating: userRating ?? this.userRating,
    );
  }

  @override
  List<Object?> get props => [data, tab, expandedIds, userRating];
}

final class CourseHomeError extends CourseHomeState {
  const CourseHomeError({required this.failure});

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

class CourseHomeCubit extends Cubit<CourseHomeState> {
  CourseHomeCubit({
    required GetEnrollmentDetailUseCase getEnrollmentDetailUseCase,
    required GetEnrollmentsUseCase getEnrollmentsUseCase,
    String enrollmentId = '',
    String? courseId,
    String? orderId,
    CourseHomeData? initialData,
  })  : _getEnrollmentDetailUseCase = getEnrollmentDetailUseCase,
        _getEnrollmentsUseCase = getEnrollmentsUseCase,
        _enrollmentId = enrollmentId.trim(),
        _courseId = _nullableTrim(courseId),
        _orderId = _nullableTrim(orderId),
        super(
          initialData != null
              ? CourseHomeLoaded(
                  data: initialData,
                  userRating: initialData.userRating,
                  expandedIds: {
                    if (initialData.sections.isNotEmpty)
                      initialData.sections.first.id,
                  },
                )
              : const CourseHomeLoading(),
        );

  final GetEnrollmentDetailUseCase _getEnrollmentDetailUseCase;
  final GetEnrollmentsUseCase _getEnrollmentsUseCase;
  String _enrollmentId;
  final String? _courseId;
  final String? _orderId;
  bool _refreshing = false;

  String get enrollmentId => _enrollmentId;

  Future<void> load() async {
    emit(const CourseHomeLoading());
    await _fetchEnrollment(silent: false);
  }

  Future<void> refresh() {
    return runPullToRefresh(
      screen: 'CourseHome',
      isBusy: () => _refreshing,
      setBusy: (busy) => _refreshing = busy,
      action: () => _fetchEnrollment(silent: true),
    );
  }

  Future<bool> _fetchEnrollment({required bool silent}) async {
    final previous = silent && state is CourseHomeLoaded
        ? state as CourseHomeLoaded
        : null;

    final resolvedId = await _resolveEnrollmentId();
    if (resolvedId == null || resolvedId.isEmpty) {
      if (silent) {
        debugPrint(
          '[PullToRefresh][CourseHome] failed: error_enrollment_missing',
        );
        return false;
      }
      emit(
        const CourseHomeError(
          failure: UnknownFailure(message: 'error_enrollment_missing'),
        ),
      );
      return false;
    }

    _enrollmentId = resolvedId;
    final result = await _getEnrollmentDetailUseCase(resolvedId);

    if (result.isSuccess) {
      final enrollment = result.dataOrNull;
      if (enrollment != null && !isClosed) {
        _emitLoaded(enrollment, previous: previous);
      }
      return true;
    }

    final failure = result.failureOrNull!;
    final fallbackId = await _findEnrollmentId(
      courseId: _courseId ?? resolvedId,
      orderId: _orderId,
    );
    if (fallbackId != null &&
        fallbackId.isNotEmpty &&
        fallbackId != resolvedId) {
      _enrollmentId = fallbackId;
      final retry = await _getEnrollmentDetailUseCase(fallbackId);
      if (isClosed) return false;
      return retry.fold(
        onFailure: (retryFailure) {
          if (silent) {
            debugPrint('[PullToRefresh][CourseHome] failed: $retryFailure');
            return false;
          }
          emit(CourseHomeError(failure: retryFailure));
          return false;
        },
        onSuccess: (enrollment) {
          _emitLoaded(enrollment, previous: previous);
          return true;
        },
      );
    }

    if (silent) {
      debugPrint('[PullToRefresh][CourseHome] failed: $failure');
      return false;
    }
    if (!isClosed) emit(CourseHomeError(failure: failure));
    return false;
  }

  void _emitLoaded(EnrollmentEntity enrollment, {CourseHomeLoaded? previous}) {
    final data = EnrollmentToCourseHomeMapper.map(enrollment);
    emit(
      CourseHomeLoaded(
        data: data,
        tab: previous?.tab ?? CourseHomeTab.content,
        userRating: previous?.userRating ?? data.userRating,
        expandedIds: previous?.expandedIds ??
            {
              if (data.sections.isNotEmpty) data.sections.first.id,
            },
      ),
    );
  }

  /// Prefer explicit enrollment id; otherwise find it via courseId / orderId
  /// in `GET /student/enrollments` (backend returns enrollment `_id`).
  Future<String?> _resolveEnrollmentId() async {
    if (_enrollmentId.isNotEmpty) return _enrollmentId;

    return _findEnrollmentId(courseId: _courseId, orderId: _orderId);
  }

  Future<String?> _findEnrollmentId({
    String? courseId,
    String? orderId,
  }) async {
    final course = courseId?.trim();
    final order = orderId?.trim();
    if ((course == null || course.isEmpty) &&
        (order == null || order.isEmpty)) {
      return null;
    }

    final result = await _getEnrollmentsUseCase();
    return result.fold(
      onFailure: (_) => null,
      onSuccess: (enrollments) {
        for (final enrollment in enrollments) {
          if (enrollment.id.isEmpty) continue;
          if (order != null &&
              order.isNotEmpty &&
              enrollment.orderId == order) {
            return enrollment.id;
          }
          if (course != null && course.isNotEmpty) {
            final courseKey = extractMongoId(course);
            if (extractMongoId(enrollment.courseId) == courseKey) {
              return enrollment.id;
            }
            final nestedCourseId = extractMongoId(enrollment.course?.id);
            if (nestedCourseId.isNotEmpty && nestedCourseId == courseKey) {
              return enrollment.id;
            }
          }
        }
        return null;
      },
    );
  }

  static String? _nullableTrim(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }

  void selectTab(CourseHomeTab value) {
    final current = state;
    if (current is! CourseHomeLoaded || current.tab == value) return;
    emit(current.copyWith(tab: value));
  }

  void toggleSection(String sectionId) {
    final current = state;
    if (current is! CourseHomeLoaded) return;
    final next = Set<String>.from(current.expandedIds);
    if (next.contains(sectionId)) {
      next.remove(sectionId);
    } else {
      next.add(sectionId);
    }
    emit(current.copyWith(expandedIds: next));
  }

  void updateUserRating(double value) {
    final current = state;
    if (current is! CourseHomeLoaded) return;
    emit(current.copyWith(userRating: value));
  }

  /// Placeholder empty data used only for type-safe widget constructors.
  static const CourseHomeData emptyData = CourseHomeData(
    titleKey: '',
    imageAsset: '',
    progress: 0,
    completedLessons: 0,
    totalLessons: 0,
    aboutKey: '',
    rating: 0,
    userRating: 0,
    lecturesCount: 0,
    hoursCount: 0,
    stats: [],
    sections: [],
  );
}
