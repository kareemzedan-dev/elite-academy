import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/features/quiz/domain/entities/quiz_data.dart';
import 'package:elite_academy/features/quiz/domain/usecases/get_quiz_attempt_usecase.dart';
import 'package:elite_academy/features/quiz/domain/usecases/get_quiz_usecase.dart';
import 'package:elite_academy/features/quiz/domain/usecases/submit_quiz_attempt_usecase.dart';

class QuizState extends Equatable {
  const QuizState({
    this.data = QuizData.empty,
    this.sessionQuestions = const [],
    this.index = 0,
    this.answers = const {},
    this.started = false,
    this.isLoading = false,
    this.isSubmitting = false,
    this.loadFailure,
    this.submitFailure,
    this.attempt,
    this.elapsedSeconds,
  });

  final QuizData data;
  final List<QuizQuestion> sessionQuestions;
  final int index;
  final Map<String, int> answers;
  final bool started;
  final bool isLoading;
  final bool isSubmitting;
  final Failure? loadFailure;
  final Failure? submitFailure;
  final QuizAttemptEntity? attempt;
  final int? elapsedSeconds;

  bool get hasStarted => started;

  int get currentIndex => index;

  int get currentQuestionNumber =>
      sessionQuestions.isEmpty ? 0 : index + 1;

  int get totalQuestions {
    final fromAttempt = (attempt?.correctCount ?? 0) + (attempt?.wrongCount ?? 0);
    if (fromAttempt > 0) return fromAttempt;
    if (attempt != null && attempt!.answers.isNotEmpty) {
      return attempt!.answers.length;
    }
    if (sessionQuestions.isNotEmpty) return sessionQuestions.length;
    if (data.questionCount > 0) return data.questionCount;
    return data.questions.length;
  }

  QuizQuestion get currentQuestion {
    if (sessionQuestions.isEmpty) {
      throw StateError('Quiz has not started. Call startQuiz() first.');
    }
    return sessionQuestions[index];
  }

  double get progress {
    if (totalQuestions == 0) return 0;
    return currentQuestionNumber / totalQuestions;
  }

  int? get selectedOptionIndex =>
      sessionQuestions.isEmpty ? null : answers[currentQuestion.id];

  bool get canGoNext => selectedOptionIndex != null;
  bool get canGoPrevious => index > 0;
  bool get isLastQuestion =>
      sessionQuestions.isNotEmpty && index >= totalQuestions - 1;
  bool get isFirstQuestion => index == 0;

  int get correctCount =>
      attempt?.correctCount ?? _clientCorrectCount;

  int get incorrectCount =>
      attempt?.wrongCount ?? _clientIncorrectCount;

  int get answeredCount => answers.length;

  int get scorePercent =>
      attempt?.scorePercent ??
      (totalQuestions == 0
          ? 0
          : ((_clientCorrectCount / totalQuestions) * 100).round());

  bool get passed =>
      attempt?.passed ?? (scorePercent >= data.passingScorePercent);

  int? get timeSpentSeconds =>
      attempt?.timeSpentSeconds ?? elapsedSeconds;

  String get timeSpentDisplay {
    final seconds = timeSpentSeconds;
    if (seconds == null || seconds < 0) return '—';
    final minutes = seconds ~/ 60;
    final rem = seconds % 60;
    return '$minutes:${rem.toString().padLeft(2, '0')}';
  }

  int get _clientCorrectCount {
    var count = 0;
    for (final q in sessionQuestions) {
      final selected = answers[q.id];
      if (selected != null && q.hasCorrectAnswer && selected == q.correctIndex) {
        count++;
      }
    }
    return count;
  }

  int get _clientIncorrectCount {
    var count = 0;
    for (final q in sessionQuestions) {
      final selected = answers[q.id];
      if (selected != null &&
          q.hasCorrectAnswer &&
          selected != q.correctIndex) {
        count++;
      }
    }
    return count;
  }

  List<QuizAnswerReview> get reviews {
    return [
      for (var i = 0; i < sessionQuestions.length; i++)
        _buildReview(i, sessionQuestions[i]),
    ];
  }

  QuizAnswerReview _buildReview(int i, QuizQuestion question) {
    final selected = answers[question.id] ?? -1;
    final userAnswer = selected >= 0 && selected < question.optionKeys.length
        ? question.optionKeys[selected]
        : '';

    final attemptAnswer = attempt?.answers
        .where((a) => a.questionId == question.id)
        .firstOrNull;

    final correctIndex = attemptAnswer?.correctChoiceIndex ??
        (question.hasCorrectAnswer ? question.correctIndex : -1);
    final correctAnswer =
        correctIndex >= 0 && correctIndex < question.optionKeys.length
            ? question.optionKeys[correctIndex]
            : '';

    final isCorrect = attemptAnswer?.isCorrect ??
        (correctIndex >= 0 ? selected == correctIndex : null);

    return QuizAnswerReview(
      questionNumber: i + 1,
      questionKey: question.questionKey,
      userAnswerKey: userAnswer,
      correctAnswerKey: correctAnswer,
      isCorrect: isCorrect,
    );
  }

  QuizState copyWith({
    QuizData? data,
    List<QuizQuestion>? sessionQuestions,
    int? index,
    Map<String, int>? answers,
    bool? started,
    bool? isLoading,
    bool? isSubmitting,
    Failure? loadFailure,
    Failure? submitFailure,
    QuizAttemptEntity? attempt,
    int? elapsedSeconds,
    bool clearLoadFailure = false,
    bool clearSubmitFailure = false,
    bool clearAttempt = false,
    bool clearElapsed = false,
  }) {
    return QuizState(
      data: data ?? this.data,
      sessionQuestions: sessionQuestions ?? this.sessionQuestions,
      index: index ?? this.index,
      answers: answers ?? this.answers,
      started: started ?? this.started,
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      loadFailure: clearLoadFailure ? null : (loadFailure ?? this.loadFailure),
      submitFailure:
          clearSubmitFailure ? null : (submitFailure ?? this.submitFailure),
      attempt: clearAttempt ? null : (attempt ?? this.attempt),
      elapsedSeconds:
          clearElapsed ? null : (elapsedSeconds ?? this.elapsedSeconds),
    );
  }

  @override
  List<Object?> get props => [
        data,
        sessionQuestions,
        index,
        answers,
        started,
        isLoading,
        isSubmitting,
        loadFailure,
        submitFailure,
        attempt,
        elapsedSeconds,
      ];
}

class QuizCubit extends Cubit<QuizState> {
  QuizCubit({
    required GetQuizUseCase getQuizUseCase,
    required SubmitQuizAttemptUseCase submitQuizAttemptUseCase,
    required GetQuizAttemptUseCase getQuizAttemptUseCase,
    required this.quizId,
    QuizData? data,
    this.courseId,
    this.courseTitle,
  })  : _getQuizUseCase = getQuizUseCase,
        _submitQuizAttemptUseCase = submitQuizAttemptUseCase,
        _getQuizAttemptUseCase = getQuizAttemptUseCase,
        super(
          QuizState(
            data: data ?? QuizData.empty,
            isLoading: data == null,
          ),
        );

  final GetQuizUseCase _getQuizUseCase;
  final SubmitQuizAttemptUseCase _submitQuizAttemptUseCase;
  final GetQuizAttemptUseCase _getQuizAttemptUseCase;
  final String quizId;
  final String? courseId;
  final String? courseTitle;
  bool _submitInFlight = false;
  DateTime? _startedAt;

  Future<void> load() async {
    if (quizId.isEmpty) {
      emit(
        state.copyWith(
          isLoading: false,
          loadFailure: const UnknownFailure(message: 'Missing quiz id'),
        ),
      );
      return;
    }

    emit(state.copyWith(isLoading: true, clearLoadFailure: true));

    final result = await _getQuizUseCase(quizId);

    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(isLoading: false, loadFailure: failure),
      ),
      onSuccess: (quiz) => emit(_stateFromQuiz(quiz, quiz.lastAttempt)),
    );
  }

  QuizState _stateFromQuiz(QuizData quiz, QuizAttemptEntity? attempt) {
    if (attempt == null) {
      return state.copyWith(
        data: quiz,
        isLoading: false,
        started: false,
        sessionQuestions: const [],
        answers: const {},
        clearAttempt: true,
        clearLoadFailure: true,
        clearElapsed: true,
      );
    }
    final session = quizSessionFromAttempt(quiz, attempt);
    return state.copyWith(
      data: quiz,
      isLoading: false,
      started: false,
      attempt: attempt,
      sessionQuestions: session.questions,
      answers: session.answers,
      elapsedSeconds: attempt.timeSpentSeconds,
      clearLoadFailure: true,
    );
  }

  void startQuiz() {
    _submitInFlight = false;
    _startedAt = DateTime.now();
    final pool = List<QuizQuestion>.of(state.data.questions);
    final takeCount = state.data.questionCount.clamp(0, pool.length);
    emit(
      state.copyWith(
        sessionQuestions: pool.take(takeCount).toList(growable: false),
        index: 0,
        answers: const {},
        started: true,
        clearAttempt: true,
        clearSubmitFailure: true,
        clearElapsed: true,
      ),
    );
  }

  void selectOption(int optionIndex) {
    if (!state.started || state.sessionQuestions.isEmpty) return;
    final next = Map<String, int>.from(state.answers);
    next[state.currentQuestion.id] = optionIndex;
    emit(state.copyWith(answers: next));
  }

  void nextQuestion() {
    if (!state.canGoNext || state.isLastQuestion) return;
    emit(state.copyWith(index: state.index + 1));
  }

  void previousQuestion() {
    if (!state.canGoPrevious) return;
    emit(state.copyWith(index: state.index - 1));
  }

  void jumpToQuestion(int index) {
    if (state.sessionQuestions.isEmpty) return;
    emit(
      state.copyWith(
        index: index.clamp(0, state.totalQuestions - 1),
      ),
    );
  }

  Future<bool> completeQuiz() async {
    if (_submitInFlight || state.isSubmitting) return false;
    if (state.attempt != null) return true;

    final quizId = state.data.id;
    if (quizId.isEmpty) {
      emit(
        state.copyWith(
          submitFailure: const UnknownFailure(message: 'Missing quiz id'),
        ),
      );
      return false;
    }

    _submitInFlight = true;
    emit(state.copyWith(isSubmitting: true, clearSubmitFailure: true));

    final payload = [
      for (final question in state.sessionQuestions)
        if (state.answers.containsKey(question.id))
          (
            questionId: question.id,
            selectedChoiceIndex: state.answers[question.id]!,
          ),
    ];

    final result = await _submitQuizAttemptUseCase(
      quizId: quizId,
      answers: payload,
    );

    return result.fold(
      onFailure: (failure) {
        _submitInFlight = false;
        emit(state.copyWith(isSubmitting: false, submitFailure: failure));
        return false;
      },
      onSuccess: (attempt) {
        _submitInFlight = false;
        final enrichedQuestions = state.sessionQuestions.map((question) {
          final answer = attempt.answers
              .where((a) => a.questionId == question.id)
              .firstOrNull;
          if (answer?.correctChoiceIndex == null) return question;
          return question.copyWith(correctIndex: answer!.correctChoiceIndex);
        }).toList(growable: false);

        emit(
          state.copyWith(
            isSubmitting: false,
            attempt: attempt,
            sessionQuestions: enrichedQuestions,
            elapsedSeconds: _startedAt == null
                ? null
                : DateTime.now().difference(_startedAt!).inSeconds,
            clearSubmitFailure: true,
          ),
        );
        return true;
      },
    );
  }

  Future<void> loadAttempt(String attemptId) async {
    emit(state.copyWith(isLoading: true, clearLoadFailure: true));
    final result = await _getQuizAttemptUseCase(attemptId);
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(isLoading: false, loadFailure: failure),
      ),
      onSuccess: (attempt) => emit(
        _stateFromQuiz(state.data, attempt).copyWith(isLoading: false),
      ),
    );
  }
}
