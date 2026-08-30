class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.questionKey,
    required this.optionKeys,
    this.correctIndex = -1,
  });

  final String id;

  /// Localization key or raw API question text.
  final String questionKey;

  /// Localization keys or raw API choice texts.
  final List<String> optionKeys;

  /// Correct choice index when known; `-1` until attempt review provides it.
  final int correctIndex;

  bool get hasCorrectAnswer => correctIndex >= 0;

  QuizQuestion copyWith({
    String? id,
    String? questionKey,
    List<String>? optionKeys,
    int? correctIndex,
  }) {
    return QuizQuestion(
      id: id ?? this.id,
      questionKey: questionKey ?? this.questionKey,
      optionKeys: optionKeys ?? this.optionKeys,
      correctIndex: correctIndex ?? this.correctIndex,
    );
  }
}

class QuizData {
  const QuizData({
    required this.id,
    required this.titleKey,
    required this.questionCount,
    required this.durationMinutes,
    required this.passingScorePercent,
    required this.retryNoteKey,
    required this.questions,
  });

  final String id;
  final String titleKey;

  /// How many questions to draw (without duplicates) per attempt.
  final int questionCount;
  final int durationMinutes;
  final int passingScorePercent;
  final String retryNoteKey;

  /// Full question pool for this course/test (not the session order).
  final List<QuizQuestion> questions;

  static const QuizData empty = QuizData(
    id: '',
    titleKey: '',
    questionCount: 0,
    durationMinutes: 0,
    passingScorePercent: 0,
    retryNoteKey: 'quiz_retry_note',
    questions: [],
  );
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

class QuizAttemptEntity {
  const QuizAttemptEntity({
    required this.id,
    required this.quizId,
    required this.scorePercent,
    required this.correctCount,
    required this.wrongCount,
    required this.passed,
    this.timeSpentSeconds,
    this.attemptNumber = 1,
    this.answers = const [],
  });

  final String id;
  final String quizId;
  final int scorePercent;
  final int correctCount;
  final int wrongCount;
  final bool passed;
  final int? timeSpentSeconds;
  final int attemptNumber;
  final List<QuizAttemptAnswerEntity> answers;
}

class QuizAttemptAnswerEntity {
  const QuizAttemptAnswerEntity({
    required this.questionId,
    required this.selectedChoiceIndex,
    this.correctChoiceIndex,
    this.isCorrect,
  });

  final String questionId;
  final int selectedChoiceIndex;
  final int? correctChoiceIndex;
  final bool? isCorrect;
}
