enum LessonPlayerNavKind { lesson, quiz, assignment }

class LessonPlayerNavTarget {
  const LessonPlayerNavTarget({
    required this.id,
    required this.kind,
  });

  final String id;
  final LessonPlayerNavKind kind;
}
