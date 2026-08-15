class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.questionKey,
    required this.optionKeys,
    required this.correctIndex,
  });

  final String id;
  final String questionKey;
  final List<String> optionKeys;
  final int correctIndex;
}

class QuizData {
  const QuizData({
    required this.titleKey,
    required this.questionCount,
    required this.durationMinutes,
    required this.passingScorePercent,
    required this.retryNoteKey,
    required this.questions,
  });

  final String titleKey;

  /// How many questions to draw (without duplicates) per attempt.
  final int questionCount;
  final int durationMinutes;
  final int passingScorePercent;
  final String retryNoteKey;

  /// Full question pool for this course/test (not the session order).
  final List<QuizQuestion> questions;
}

class QuizAnswerReview {
  const QuizAnswerReview({
    required this.questionNumber,
    required this.questionKey,
    required this.userAnswerKey,
    required this.correctAnswerKey,
    required this.isCorrect,
  });

  final int questionNumber;
  final String questionKey;
  final String userAnswerKey;
  final String correctAnswerKey;
  final bool isCorrect;
}
