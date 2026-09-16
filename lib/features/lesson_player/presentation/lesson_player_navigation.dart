import 'package:flutter/material.dart';
import 'package:elite_academy/core/auth/auth_prompt_reason.dart';
import 'package:elite_academy/core/auth/auth_required_action.dart';
import 'package:elite_academy/features/assignment/presentation/views/assignment_view.dart';
import 'package:elite_academy/features/lesson_player/domain/entities/lesson_player_data.dart';
import 'package:elite_academy/features/lesson_player/domain/entities/lesson_player_nav_target.dart';
import 'package:elite_academy/features/lesson_player/presentation/views/lesson_player_view.dart';
import 'package:elite_academy/features/quiz/presentation/views/quiz_intro_view.dart';

Future<void> openLessonPlayerNavTarget(
  BuildContext context, {
  required LessonPlayerNavTarget target,
  required List<LessonPlayerNavTarget> playlist,
  bool isFreeTrial = false,
  bool replace = false,
  String? courseId,
  String? courseTitle,
}) async {
  final allowGuestFreeTrial =
      isFreeTrial && target.kind == LessonPlayerNavKind.lesson;
  if (!allowGuestFreeTrial) {
    final reason = switch (target.kind) {
      LessonPlayerNavKind.lesson => AuthPromptReason.lesson,
      LessonPlayerNavKind.quiz => AuthPromptReason.quiz,
      LessonPlayerNavKind.assignment => AuthPromptReason.assignment,
    };
    final ok = await AuthRequiredAction.ensure(context, reason: reason);
    if (!ok || !context.mounted) return;
  }

  final route = MaterialPageRoute<void>(
    builder: (_) => switch (target.kind) {
      LessonPlayerNavKind.lesson => LessonPlayerView(
          lessonId: target.id,
          playlist: playlist,
          isFreeTrial: isFreeTrial,
        ),
      LessonPlayerNavKind.quiz => QuizIntroView(
          quizId: target.id,
          courseId: courseId,
          courseTitle: courseTitle,
        ),
      LessonPlayerNavKind.assignment => AssignmentView(
          assignmentId: target.id,
        ),
    },
  );

  if (replace) {
    await Navigator.of(context).pushReplacement(route);
    return;
  }
  await Navigator.of(context).push(route);
}

LessonPlayerNavTarget? lessonQuizNavTarget(LessonPlayerData data) {
  final quizId = data.quizId?.trim();
  if (data.locked || quizId == null || quizId.isEmpty) return null;
  return LessonPlayerNavTarget(id: quizId, kind: LessonPlayerNavKind.quiz);
}

LessonPlayerNavTarget? lessonAssignmentNavTarget(LessonPlayerData data) {
  final assignmentId = data.assignmentId?.trim();
  if (data.locked || assignmentId == null || assignmentId.isEmpty) {
    return null;
  }
  return LessonPlayerNavTarget(
    id: assignmentId,
    kind: LessonPlayerNavKind.assignment,
  );
}

Future<void> openLessonQuiz({
  required BuildContext context,
  required LessonPlayerData data,
  String? courseId,
  String? courseTitle,
}) async {
  final target = lessonQuizNavTarget(data);
  if (target == null) return;
  await openLessonPlayerNavTarget(
    context,
    target: target,
    playlist: const [],
    courseId: courseId,
    courseTitle: courseTitle,
  );
}

Future<void> openLessonAssignment({
  required BuildContext context,
  required LessonPlayerData data,
}) async {
  final target = lessonAssignmentNavTarget(data);
  if (target == null) return;
  await openLessonPlayerNavTarget(
    context,
    target: target,
    playlist: const [],
  );
}

LessonPlayerNavTarget? lessonPlayerNeighbor({
  required List<LessonPlayerNavTarget> playlist,
  required String currentId,
  required int offset,
}) {
  if (playlist.isEmpty || currentId.isEmpty) return null;
  final index = playlist.indexWhere((item) => item.id == currentId);
  if (index < 0) return null;
  final nextIndex = index + offset;
  if (nextIndex < 0 || nextIndex >= playlist.length) return null;
  return playlist[nextIndex];
}
