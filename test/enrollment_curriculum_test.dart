import 'package:elite_academy/features/learning/data/models/enrollment_model.dart';
import 'package:elite_academy/features/learning/domain/entities/enrollment_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('merges section quizzes/assignments and leftover top-level items', () {
    final enrollment = EnrollmentModel.fromJson({
      '_id': 'e1',
      'userId': 'u1',
      'courseId': 'c1',
      'status': 'active',
      'enrolledAt': '2026-01-01T00:00:00.000Z',
      'progress': {
        'percent': 20,
        'lessonsCompletedCount': 1,
        'totalLessons': 4,
        'timeSpentSeconds': 0,
      },
      'course': {
        '_id': 'c1',
        'title': 'Calculus',
        'sections': [
          {
            '_id': 's1',
            'title': 'Limits',
            'order': 1,
            'lessons': [
              {'_id': 'l1', 'title': 'Intro', 'order': 1, 'type': 'lesson'},
            ],
            'quizzes': [
              {
                '_id': 'q1',
                'title': 'Section quiz',
                'order': 2,
                'sectionId': 's1',
              },
            ],
            'assignments': [
              {
                '_id': 'a1',
                'title': 'Section homework',
                'order': 3,
                'sectionId': 's1',
              },
            ],
          },
        ],
      },
      'quizzes': [
        {'_id': 'q1', 'title': 'Section quiz', 'sectionId': 's1'},
        {'_id': 'q2', 'title': 'Final quiz'},
      ],
      'assignments': [
        {'_id': 'a2', 'title': 'Course paper'},
      ],
    });

    expect(enrollment.curriculum.length, 2);

    final section = enrollment.curriculum.first;
    expect(section.items.map((item) => item.id), ['l1', 'q1', 'a1']);
    expect(section.items[1].type, CurriculumItemType.quiz);
    expect(section.items[2].type, CurriculumItemType.assignment);

    final leftover = enrollment.curriculum.last;
    expect(leftover.id, 'course-assessments');
    expect(leftover.title, 'course_home_assessments');
    expect(leftover.items.map((item) => item.id), ['q2', 'a2']);
  });

  test('production lesson pointers stay on the lesson, not extra rows', () {
    final enrollment = EnrollmentModel.fromJson({
      '_id': 'e1',
      'userId': 'u1',
      'courseId': {
        '_id': 'c1',
        'title': 'UI/UX',
        'curriculum': [
          {
            '_id': 's2',
            'title': 'المحتوى الأساسي',
            'order': 2,
            'lessons': [
              {
                '_id': 'l1',
                'title': 'الدرس الأول',
                'order': 1,
                'quizId': null,
                'assignmentId': null,
              },
              {
                '_id': 'l2',
                'title': 'الدرس الختامي',
                'order': 2,
                'quizId': 'quiz-1',
                'assignmentId': 'asg-1',
              },
            ],
          },
        ],
      },
      'status': 'active',
      'enrolledAt': '2026-01-01T00:00:00.000Z',
      'progress': {
        'percent': 0,
        'lessonsCompletedCount': 0,
        'totalLessons': 2,
        'timeSpentSeconds': 0,
      },
    });

    expect(enrollment.curriculum, hasLength(1));
    final items = enrollment.curriculum.single.items;
    expect(items.map((item) => item.id), ['l1', 'l2']);
    expect(items.every((item) => item.type == CurriculumItemType.lesson), isTrue);
    expect(items.first.quizId, isNull);
    expect(items.first.assignmentId, isNull);
    expect(items.last.quizId, 'quiz-1');
    expect(items.last.assignmentId, 'asg-1');
    expect(items.last.id, isNot(items.last.quizId));
  });
}
