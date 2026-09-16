import 'package:elite_academy/features/learning/data/models/lesson_model.dart';
import 'package:elite_academy/features/lesson_player/domain/entities/lesson_player_nav_target.dart';
import 'package:elite_academy/features/lesson_player/domain/mappers/lesson_to_player_mapper.dart';
import 'package:elite_academy/features/lesson_player/presentation/lesson_player_navigation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses quizId and assignmentId together without using lesson id', () {
    final lesson = LessonModel.fromJson({
      '_id': '6aa47fe177009de95ba75a2a',
      'title': 'الدرس الختامي',
      'quizId': '6aa47fe177009de95ba75a2e',
      'assignmentId': '6aa47fe177009de95ba75a34',
    });

    expect(lesson.id, '6aa47fe177009de95ba75a2a');
    expect(lesson.quizId, '6aa47fe177009de95ba75a2e');
    expect(lesson.assignmentId, '6aa47fe177009de95ba75a34');
    expect(lesson.quizId, isNot(lesson.id));
    expect(lesson.assignmentId, isNot(lesson.id));
  });

  test('null quizId and assignmentId stay null', () {
    final lesson = LessonModel.fromJson({
      '_id': 'l1',
      'title': 'Intro',
      'quizId': null,
      'assignmentId': null,
    });
    expect(lesson.quizId, isNull);
    expect(lesson.assignmentId, isNull);
  });

  test('missing quizId and assignmentId stay null', () {
    final lesson = LessonModel.fromJson({
      '_id': 'l1',
      'title': 'Intro',
    });
    expect(lesson.quizId, isNull);
    expect(lesson.assignmentId, isNull);
  });

  test('mapper and nav targets use quizId/assignmentId not lessonId', () {
    final data = LessonToPlayerMapper.map(
      LessonModel.fromJson({
        '_id': 'lesson-1',
        'title': 'Closing',
        'quizId': 'quiz-1',
        'assignmentId': 'asg-1',
        'locked': false,
      }),
    );

    expect(data.quizId, 'quiz-1');
    expect(data.assignmentId, 'asg-1');

    final quiz = lessonQuizNavTarget(data);
    final assignment = lessonAssignmentNavTarget(data);
    expect(quiz, isNotNull);
    expect(assignment, isNotNull);
    expect(quiz!.id, 'quiz-1');
    expect(quiz.kind, LessonPlayerNavKind.quiz);
    expect(assignment!.id, 'asg-1');
    expect(assignment.kind, LessonPlayerNavKind.assignment);
    expect(quiz.id, isNot('lesson-1'));
    expect(assignment.id, isNot('lesson-1'));
  });

  test('locked lesson has no quiz or assignment actions', () {
    final data = LessonToPlayerMapper.map(
      LessonModel.fromJson({
        '_id': 'lesson-1',
        'title': 'Locked',
        'quizId': 'quiz-1',
        'assignmentId': 'asg-1',
        'locked': true,
      }),
    );
    expect(lessonQuizNavTarget(data), isNull);
    expect(lessonAssignmentNavTarget(data), isNull);
  });

  test('null ids produce no nav targets', () {
    final data = LessonToPlayerMapper.map(
      LessonModel.fromJson({'_id': 'lesson-1', 'title': 'Intro'}),
    );
    expect(lessonQuizNavTarget(data), isNull);
    expect(lessonAssignmentNavTarget(data), isNull);
  });
}
