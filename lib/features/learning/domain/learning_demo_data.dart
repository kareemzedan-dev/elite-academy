import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/features/learning/domain/entities/learning_course.dart';

class LearningDemoData {
  LearningDemoData._();

  static const List<LearningCourse> courses = [
    LearningCourse(
      id: 'calc-1',
      titleKey: 'learning_course_calculus',
      imageAsset: AssetsManager.courseThumbnail,
      rating: 4.8,
      maxRating: 5.0,
      lecturesCount: 10,
      progress: 0.75,
      status: LearningCourseStatus.inProgress,
      isFavorite: false,
    ),
    LearningCourse(
      id: 'research-progress',
      titleKey: 'learning_course_research',
      imageAsset: AssetsManager.courseImage1,
      rating: 4.8,
      maxRating: 5.0,
      lecturesCount: 24,
      progress: 0.49,
      status: LearningCourseStatus.inProgress,
      isFavorite: false,
    ),
    LearningCourse(
      id: 'research-1',
      titleKey: 'learning_course_research',
      imageAsset: AssetsManager.courseThumbnail,
      rating: 4.8,
      maxRating: 5.0,
      lecturesCount: 24,
      progress: 1.0,
      status: LearningCourseStatus.completed,
      isFavorite: false,
    ),
    LearningCourse(
      id: 'research-2',
      titleKey: 'learning_course_research',
      imageAsset: AssetsManager.courseImage2,
      rating: 4.8,
      maxRating: 5.0,
      lecturesCount: 24,
      progress: 1.0,
      status: LearningCourseStatus.completed,
      isFavorite: false,
    ),
  ];
}
