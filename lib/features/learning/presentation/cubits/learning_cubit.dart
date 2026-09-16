import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/utils/pull_to_refresh.dart';
import 'package:elite_academy/features/learning/domain/entities/enrollment_entity.dart';
import 'package:elite_academy/features/learning/domain/entities/learning_course.dart';
import 'package:elite_academy/features/learning/domain/usecases/get_enrollments_usecase.dart';

sealed class LearningState extends Equatable {
  const LearningState();
}

final class LearningInitial extends LearningState {
  const LearningInitial();

  @override
  List<Object?> get props => [];
}

final class LearningLoading extends LearningState {
  const LearningLoading();

  @override
  List<Object?> get props => [];
}

final class LearningLoaded extends LearningState {
  const LearningLoaded({
    required this.courses,
    this.filter = LearningFilter.all,
    this.favoriteIds = const {},
    this.supportBadge = 0,
    this.notificationBadge = 0,
    this.enrolledCount = 0,
    this.completedCount = 0,
    this.avgProgressPercent = 0,
    this.totalTimeSpentMinutes = 0,
  });

  final List<LearningCourse> courses;
  final LearningFilter filter;
  final Set<String> favoriteIds;
  final int supportBadge;
  final int notificationBadge;
  final int enrolledCount;
  final int completedCount;
  final double avgProgressPercent;
  final int totalTimeSpentMinutes;

  bool get isEmpty => courses.isEmpty;

  List<LearningCourse> get visibleCourses {
    final filtered = switch (filter) {
      LearningFilter.all => courses,
      LearningFilter.inProgress => courses
          .where((c) => c.status == LearningCourseStatus.inProgress)
          .toList(),
      LearningFilter.completed => courses
          .where((c) => c.status == LearningCourseStatus.completed)
          .toList(),
    };

    return filtered
        .map(
          (c) => LearningCourse(
            enrollmentId: c.enrollmentId,
            courseId: c.courseId,
            titleKey: c.titleKey,
            imageAsset: c.imageAsset,
            rating: c.rating,
            maxRating: c.maxRating,
            lecturesCount: c.lecturesCount,
            progress: c.progress,
            status: c.status,
            isFavorite: favoriteIds.contains(c.courseId) || c.isFavorite,
          ),
        )
        .toList();
  }

  LearningLoaded copyWith({
    List<LearningCourse>? courses,
    LearningFilter? filter,
    Set<String>? favoriteIds,
    int? supportBadge,
    int? notificationBadge,
    int? enrolledCount,
    int? completedCount,
    double? avgProgressPercent,
    int? totalTimeSpentMinutes,
  }) {
    return LearningLoaded(
      courses: courses ?? this.courses,
      filter: filter ?? this.filter,
      favoriteIds: favoriteIds ?? this.favoriteIds,
      supportBadge: supportBadge ?? this.supportBadge,
      notificationBadge: notificationBadge ?? this.notificationBadge,
      enrolledCount: enrolledCount ?? this.enrolledCount,
      completedCount: completedCount ?? this.completedCount,
      avgProgressPercent: avgProgressPercent ?? this.avgProgressPercent,
      totalTimeSpentMinutes:
          totalTimeSpentMinutes ?? this.totalTimeSpentMinutes,
    );
  }

  @override
  List<Object?> get props => [
        courses,
        filter,
        favoriteIds,
        supportBadge,
        notificationBadge,
        enrolledCount,
        completedCount,
        avgProgressPercent,
        totalTimeSpentMinutes,
      ];
}

final class LearningEmpty extends LearningState {
  const LearningEmpty({
    this.supportBadge = 0,
    this.notificationBadge = 0,
  });

  final int supportBadge;
  final int notificationBadge;

  @override
  List<Object?> get props => [supportBadge, notificationBadge];
}

final class LearningError extends LearningState {
  const LearningError({
    required this.failure,
    this.supportBadge = 0,
    this.notificationBadge = 0,
  });

  final Failure failure;
  final int supportBadge;
  final int notificationBadge;

  @override
  List<Object?> get props => [failure, supportBadge, notificationBadge];
}

class LearningCubit extends Cubit<LearningState> {
  LearningCubit({
    required GetEnrollmentsUseCase getEnrollmentsUseCase,
    int supportBadge = 0,
    int notificationBadge = 0,
  })  : _getEnrollmentsUseCase = getEnrollmentsUseCase,
        _supportBadge = supportBadge,
        _notificationBadge = notificationBadge,
        super(const LearningInitial());

  final GetEnrollmentsUseCase _getEnrollmentsUseCase;
  final int _supportBadge;
  final int _notificationBadge;
  bool _refreshing = false;

  Future<void> load() async {
    emit(const LearningLoading());
    await _fetchEnrollments(silent: false);
  }

  Future<void> refresh() {
    return runPullToRefresh(
      screen: 'Learning',
      isBusy: () => _refreshing,
      setBusy: (busy) => _refreshing = busy,
      action: () => _fetchEnrollments(silent: true),
    );
  }

  Future<bool> _fetchEnrollments({required bool silent}) async {
    final previous = silent && state is LearningLoaded
        ? state as LearningLoaded
        : null;
    final result = await _getEnrollmentsUseCase();

    return result.fold(
      onFailure: (failure) {
        if (silent) {
          debugPrint('[PullToRefresh][Learning] failed: $failure');
          return false;
        }
        emit(LearningError(
          failure: failure,
          supportBadge: _supportBadge,
          notificationBadge: _notificationBadge,
        ));
        return false;
      },
      onSuccess: (enrollments) {
        if (enrollments.isEmpty) {
          emit(LearningEmpty(
            supportBadge: _supportBadge,
            notificationBadge: _notificationBadge,
          ));
        } else {
          final courses = enrollments
              .map(_mapEnrollmentToCourse)
              .where(
                (c) => c.enrollmentId.isNotEmpty || c.courseId.isNotEmpty,
              )
              .toList();
          final completed = enrollments
              .where((e) => e.status == EnrollmentStatus.completed)
              .length;
          final avg = enrollments.isEmpty
              ? 0.0
              : enrollments
                      .map((e) => e.progress.percent)
                      .fold<double>(0, (a, b) => a + b) /
                  enrollments.length;
          final minutes = enrollments
              .map((e) => e.progress.timeSpentSeconds)
              .fold<int>(0, (a, b) => a + b) ~/
              60;
          emit(LearningLoaded(
            courses: courses,
            filter: previous?.filter ?? LearningFilter.all,
            favoriteIds: previous?.favoriteIds ?? const {},
            supportBadge: _supportBadge,
            notificationBadge: _notificationBadge,
            enrolledCount: enrollments.length,
            completedCount: completed,
            avgProgressPercent: avg,
            totalTimeSpentMinutes: minutes,
          ));
        }
        return true;
      },
    );
  }

  LearningCourse _mapEnrollmentToCourse(EnrollmentEntity enrollment) {
    final status = switch (enrollment.status) {
      EnrollmentStatus.completed => LearningCourseStatus.completed,
      _ => LearningCourseStatus.inProgress,
    };

    return LearningCourse(
      enrollmentId: enrollment.id,
      courseId: enrollment.courseId,
      titleKey: enrollment.courseTitle,
      imageAsset: enrollment.courseThumbnailUrl?.trim() ?? '',
      rating: enrollment.courseRatingAvg,
      maxRating: 5.0,
      lecturesCount: enrollment.progress.totalLessons,
      progress: enrollment.progress.percent / 100,
      status: status,
      isFavorite: false,
    );
  }

  void selectFilter(LearningFilter value) {
    final current = state;
    if (current is! LearningLoaded || current.filter == value) return;
    emit(current.copyWith(filter: value));
  }

  void toggleFavorite(String courseId) {
    final current = state;
    if (current is! LearningLoaded) return;
    if (courseId.isEmpty) return;

    final next = Set<String>.from(current.favoriteIds);
    if (next.contains(courseId)) {
      next.remove(courseId);
    } else {
      next.add(courseId);
    }
    emit(current.copyWith(favoriteIds: next));
  }
}
