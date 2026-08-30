import 'package:flutter/material.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/features/course_details/presentation/views/course_details_view.dart';
import 'package:elite_academy/features/home/domain/entities/course_card_data.dart';
import 'package:elite_academy/features/home/presentation/widgets/course_grid_card.dart';

/// Horizontal course carousel used on Home featured / recommended sections.
class CourseCardsHorizontalList extends StatelessWidget {
  const CourseCardsHorizontalList({
    super.key,
    required this.courses,
    this.onFavoriteTap,
    this.onCourseTap,
  });

  final List<CourseCardData> courses;
  final ValueChanged<CourseCardData>? onFavoriteTap;
  final ValueChanged<CourseCardData>? onCourseTap;

  @override
  Widget build(BuildContext context) {
    if (courses.isEmpty) return const SizedBox.shrink();

    final cardWidth = AppSizes.isMobile ? AppSizes.w(168) : AppSizes.w(200);
    // Match grid card proportions (mobile aspect ≈ 0.70 → taller than wide).
    final cardHeight = cardWidth / 0.70;

    return SizedBox(
      height: cardHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: courses.length,
        separatorBuilder: (_, _) => SizedBox(width: AppSizes.p12),
        itemBuilder: (context, index) {
          final course = courses[index];
          return SizedBox(
            width: cardWidth,
            child: CourseGridCard(
              key: ValueKey<String>(course.id ?? 'course-$index'),
              course: course,
              onFavoriteTap: onFavoriteTap == null
                  ? null
                  : () => onFavoriteTap!(course),
              onTap: () {
                if (onCourseTap != null) {
                  onCourseTap!(course);
                  return;
                }
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => CourseDetailsView(courseId: course.id),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
