import 'package:flutter/material.dart';
import 'package:elite_academy/features/course_details/presentation/views/course_details_view.dart';
import 'package:elite_academy/features/course_home/presentation/views/course_home_view.dart';
import 'package:elite_academy/features/home/domain/entities/course_card_data.dart';

void openCourseFromCard(BuildContext context, CourseCardData course) {
  if (course.isEnrolled) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CourseHomeView(
          enrollmentId: course.enrollmentId,
          courseId: course.id,
        ),
      ),
    );
    return;
  }

  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => CourseDetailsView(courseId: course.id),
    ),
  );
}
