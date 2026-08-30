import 'package:equatable/equatable.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/features/home/domain/entities/course_card_data.dart';

enum SectionCoursesStatus { loading, loaded, empty, error }

class SectionCoursesState extends Equatable {
  const SectionCoursesState({
    required this.section,
    required this.titleKey,
    required this.courses,
    this.query = '',
    this.status = SectionCoursesStatus.loading,
    this.failure,
  });

  final String section;
  final String titleKey;
  final List<CourseCardData> courses;
  final String query;
  final SectionCoursesStatus status;
  final Failure? failure;

  int get totalCount => filteredCourses.length;

  List<CourseCardData> get filteredCourses {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return courses;
    return courses
        .where((c) => c.titleKey.toLowerCase().contains(q))
        .toList();
  }

  SectionCoursesState copyWith({
    String? query,
    List<CourseCardData>? courses,
    SectionCoursesStatus? status,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return SectionCoursesState(
      section: section,
      titleKey: titleKey,
      courses: courses ?? this.courses,
      query: query ?? this.query,
      status: status ?? this.status,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props =>
      [section, titleKey, courses, query, status, failure];
}
