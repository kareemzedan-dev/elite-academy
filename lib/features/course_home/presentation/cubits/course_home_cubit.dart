import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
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
    CourseHomeData? initialData,
  })  : _getEnrollmentDetailUseCase = getEnrollmentDetailUseCase,
        _getEnrollmentsUseCase = getEnrollmentsUseCase,
        _enrollmentId = enrollmentId.trim(),
        _courseId = courseId?.trim(),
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

  String get enrollmentId => _enrollmentId;

  Future<void> load() async {
    emit(const CourseHomeLoading());

    final resolvedId = await _resolveEnrollmentId();
    if (resolvedId == null || resolvedId.isEmpty) {
      emit(
        const CourseHomeError(
          failure: UnknownFailure(message: 'error_enrollment_missing'),
        ),
      );
      return;
    }

    _enrollmentId = resolvedId;
    final result = await _getEnrollmentDetailUseCase(resolvedId);

    if (result.isSuccess) {
      final enrollment = result.dataOrNull;
      if (enrollment != null && !isClosed) {
        _emitLoaded(enrollment);
      }
      return;
    }

    // Caller may have passed a courseId as enrollmentId by mistake.
    final failure = result.failureOrNull!;
    final fallbackId = await _findEnrollmentIdByCourseId(resolvedId);
    if (fallbackId != null &&
        fallbackId.isNotEmpty &&
        fallbackId != resolvedId) {
      _enrollmentId = fallbackId;
      final retry = await _getEnrollmentDetailUseCase(fallbackId);
      if (isClosed) return;
      retry.fold(
        onFailure: (retryFailure) =>
            emit(CourseHomeError(failure: retryFailure)),
        onSuccess: _emitLoaded,
      );
      return;
    }

    if (!isClosed) emit(CourseHomeError(failure: failure));
  }

  void _emitLoaded(EnrollmentEntity enrollment) {
    final data = EnrollmentToCourseHomeMapper.map(enrollment);
    emit(
      CourseHomeLoaded(
        data: data,
        userRating: data.userRating,
        expandedIds: {
          if (data.sections.isNotEmpty) data.sections.first.id,
        },
      ),
    );
  }

  /// Prefer explicit enrollment id; otherwise find it via courseId in
  /// `GET /student/enrollments` (backend returns enrollment `_id`).
  Future<String?> _resolveEnrollmentId() async {
    if (_enrollmentId.isNotEmpty) return _enrollmentId;

    final byCourse = await _findEnrollmentIdByCourseId(_courseId);
    if (byCourse != null && byCourse.isNotEmpty) return byCourse;

    return null;
  }

  Future<String?> _findEnrollmentIdByCourseId(String? courseId) async {
    final normalized = courseId?.trim();
    if (normalized == null || normalized.isEmpty) return null;

    final result = await _getEnrollmentsUseCase();
    return result.fold(
      onFailure: (_) => null,
      onSuccess: (enrollments) {
        for (final enrollment in enrollments) {
          if (enrollment.id.isEmpty) continue;
          if (enrollment.courseId == normalized) return enrollment.id;
          final nestedCourseId = enrollment.course?.id;
          if (nestedCourseId != null && nestedCourseId == normalized) {
            return enrollment.id;
          }
        }
        return null;
      },
    );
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
