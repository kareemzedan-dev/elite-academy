import 'package:elite_academy/features/notifications/presentation/notification_router.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('does not treat quiz/assignment/lesson ids as courses', () {
    expect(
      NotificationRouter.classify(
        type: 'quiz_graded',
        relatedEntityType: 'quiz',
      ),
      NotificationNavKind.quiz,
    );
    expect(
      NotificationRouter.classify(
        type: 'assignment_graded',
        relatedEntityType: 'assignment',
      ),
      NotificationNavKind.assignment,
    );
    expect(
      NotificationRouter.classify(
        type: 'new_lesson',
        relatedEntityType: 'lesson',
      ),
      NotificationNavKind.lesson,
    );
    expect(
      NotificationRouter.classify(
        type: 'course_update',
        relatedEntityType: 'course',
      ),
      NotificationNavKind.course,
    );
  });

  test('entity type wins over a course-like notification type', () {
    expect(
      NotificationRouter.classify(
        type: 'course_quiz_ready',
        relatedEntityType: 'quiz',
      ),
      NotificationNavKind.quiz,
    );
  });
}
