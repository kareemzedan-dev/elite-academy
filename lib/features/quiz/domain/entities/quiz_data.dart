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
    this.lastAttempt,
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

  /// Restored attempt when GET quiz (or stored attempt id) provides one.
  final QuizAttemptEntity? lastAttempt;

  QuizData copyWith({
    String? id,
    String? titleKey,
    int? questionCount,
    int? durationMinutes,
    int? passingScorePercent,
    String? retryNoteKey,
    List<QuizQuestion>? questions,
    QuizAttemptEntity? lastAttempt,
    bool clearLastAttempt = false,
  }) {
    return QuizData(
      id: id ?? this.id,
      titleKey: titleKey ?? this.titleKey,
      questionCount: questionCount ?? this.questionCount,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      passingScorePercent: passingScorePercent ?? this.passingScorePercent,
      retryNoteKey: retryNoteKey ?? this.retryNoteKey,
      questions: questions ?? this.questions,
      lastAttempt: clearLastAttempt ? null : (lastAttempt ?? this.lastAttempt),
    );
  }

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

({List<QuizQuestion> questions, Map<String, int> answers}) quizSessionFromAttempt(
  QuizData quiz,
  QuizAttemptEntity attempt,
) {
  final byId = {for (final question in quiz.questions) question.id: question};
  final questions = <QuizQuestion>[];
  final answers = <String, int>{};
  for (final answer in attempt.answers) {
    final question = byId[answer.questionId];
    if (question == null) continue;
    answers[answer.questionId] = answer.selectedChoiceIndex;
    questions.add(
      question.copyWith(
        correctIndex: answer.correctChoiceIndex ?? question.correctIndex,
      ),
    );
  }
  if (questions.isEmpty) {
    return (questions: quiz.questions, answers: answers);
  }
  return (questions: questions, answers: answers);
}

class QuizAnswerReview {
  const QuizAnswerReview({
    required this.questionNumber,
    required this.questionKey,
    required this.userAnswerKey,
    required this.correctAnswerKey,
    this.isCorrect,
  });

  final int questionNumber;
  final String questionKey;
  final String userAnswerKey;
  final String correctAnswerKey;

  /// Null when the attempt payload does not include correctness.
  final bool? isCorrect;

  bool get hasCorrectness => isCorrect != null;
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
