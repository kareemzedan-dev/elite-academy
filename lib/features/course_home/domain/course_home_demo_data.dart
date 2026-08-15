import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/features/course_home/domain/entities/course_home_data.dart';

class CourseHomeDemoData {
  CourseHomeDemoData._();

  static const CourseHomeData demo = CourseHomeData(
    titleKey: 'learning_course_calculus',
    imageAsset: AssetsManager.courseThumbnail,
    progress: 0.75,
    completedLessons: 7,
    totalLessons: 10,
    aboutKey: 'course_home_about_body',
    rating: 4.8,
    userRating: 4.0,
    lecturesCount: 24,
    hoursCount: 8,
    stats: [
      CourseHomeStat(
        kind: CourseHomeStatKind.completedLessons,
        labelKey: 'course_home_stat_completed',
        valueKey: 'course_home_stat_completed_value',
      ),
      CourseHomeStat(
        kind: CourseHomeStatKind.timeSpent,
        labelKey: 'course_home_stat_time',
        valueKey: 'course_home_stat_time_value',
      ),
      CourseHomeStat(
        kind: CourseHomeStatKind.lastActivity,
        labelKey: 'course_home_stat_activity',
        valueKey: 'course_home_stat_activity_value',
      ),
    ],
    sections: [
      CourseHomeSection(
        id: '1',
        titleKey: 'course_home_section_1_title',
        subtitleKey: 'course_home_section_1_subtitle',
        items: [
          CourseHomeItem(
            id: 'l1',
            titleKey: 'course_home_lesson_1',
            subtitleKey: 'course_home_duration_12',
            type: CourseHomeItemType.lesson,
            state: CourseHomeItemState.completed,
          ),
          CourseHomeItem(
            id: 'l2',
            titleKey: 'course_home_lesson_2',
            subtitleKey: 'course_home_duration_17',
            type: CourseHomeItemType.lesson,
            state: CourseHomeItemState.completed,
          ),
          CourseHomeItem(
            id: 'q1',
            titleKey: 'course_home_quiz_1',
            subtitleKey: 'course_home_quiz_meta_1',
            type: CourseHomeItemType.quiz,
            state: CourseHomeItemState.locked,
          ),
          CourseHomeItem(
            id: 'a1',
            titleKey: 'course_home_assignment_1',
            subtitleKey: 'course_home_assignment_meta_1',
            type: CourseHomeItemType.assignment,
            state: CourseHomeItemState.locked,
          ),
        ],
      ),
      CourseHomeSection(
        id: '2',
        titleKey: 'course_home_section_2_title',
        subtitleKey: 'course_home_section_2_subtitle',
        items: [
          CourseHomeItem(
            id: 'l5',
            titleKey: 'course_home_lesson_5',
            subtitleKey: 'course_home_duration_18',
            type: CourseHomeItemType.lesson,
            state: CourseHomeItemState.completed,
          ),
          CourseHomeItem(
            id: 'l6',
            titleKey: 'course_home_lesson_6',
            subtitleKey: 'course_home_duration_928',
            type: CourseHomeItemType.lesson,
            state: CourseHomeItemState.active,
          ),
          CourseHomeItem(
            id: 'q3',
            titleKey: 'course_home_quiz_3',
            subtitleKey: 'course_home_quiz_meta_3',
            type: CourseHomeItemType.quiz,
            state: CourseHomeItemState.locked,
          ),
        ],
      ),
      CourseHomeSection(
        id: '3',
        titleKey: 'course_home_section_3_title',
        subtitleKey: 'course_home_section_3_subtitle',
        items: [],
      ),
    ],
  );
}
