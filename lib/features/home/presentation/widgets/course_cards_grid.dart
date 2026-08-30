import 'package:flutter/material.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/features/course_details/presentation/views/course_details_view.dart';
import 'package:elite_academy/features/home/domain/entities/course_card_data.dart';
import 'package:elite_academy/features/home/presentation/widgets/course_grid_card.dart';

/// Shared responsive course grid used on Home and catalog screens.
class CourseCardsGrid extends StatelessWidget {
  const CourseCardsGrid({
    super.key,
    required this.courses,
    this.shrinkWrap = true,
    this.physics = const NeverScrollableScrollPhysics(),
    this.padding,
    this.onFavoriteTap,
    this.onCourseTap,
  });

  final List<CourseCardData> courses;
  final bool shrinkWrap;
  final ScrollPhysics? physics;
  final EdgeInsetsGeometry? padding;
  final ValueChanged<CourseCardData>? onFavoriteTap;
  final ValueChanged<CourseCardData>? onCourseTap;

  @override
  Widget build(BuildContext context) {
    final crossAxisCount = AppSizes.isTablet || AppSizes.isDesktop ? 3 : 2;
    final aspect = AppSizes.isMobile ? 0.70 : 0.76;

    return GridView.builder(
      shrinkWrap: shrinkWrap,
      physics: physics,
      padding: padding,
      itemCount: courses.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: AppSizes.p12,
        mainAxisSpacing: AppSizes.p12,
        childAspectRatio: aspect,
      ),
      itemBuilder: (context, index) {
        final course = courses[index];
        return CourseGridCard(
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
        );
      },
    );
  }
}
