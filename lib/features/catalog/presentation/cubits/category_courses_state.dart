import 'package:equatable/equatable.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/features/home/domain/entities/category_item.dart';
import 'package:elite_academy/features/home/domain/entities/course_card_data.dart';

enum CategoryCoursesStatus { loading, loaded, empty, error }

class CategoryCoursesState extends Equatable {
  const CategoryCoursesState({
    required this.category,
    required this.courses,
    this.query = '',
    this.status = CategoryCoursesStatus.loading,
    this.failure,
  });

  final CategoryItem category;
  final List<CourseCardData> courses;
  final String query;
  final CategoryCoursesStatus status;
  final Failure? failure;

  int get totalCount => filteredCourses.length;

  List<CourseCardData> get filteredCourses {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return courses;
    return courses
        .where((c) => c.titleKey.toLowerCase().contains(q))
        .toList();
  }

  CategoryCoursesState copyWith({
    String? query,
    List<CourseCardData>? courses,
    CategoryCoursesStatus? status,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return CategoryCoursesState(
      category: category,
      courses: courses ?? this.courses,
      query: query ?? this.query,
      status: status ?? this.status,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [category, courses, query, status, failure];
}
