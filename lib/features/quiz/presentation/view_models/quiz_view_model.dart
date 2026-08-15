import 'dart:math';

import 'package:flutter/material.dart';
import 'package:elite_academy/features/quiz/domain/entities/quiz_data.dart';
import 'package:elite_academy/features/quiz/domain/quiz_demo_data.dart';

class QuizViewModel extends ChangeNotifier {
  QuizViewModel({QuizData? data}) : data = data ?? QuizDemoData.demo;

  /// Full course/test question pool (source of truth for this quiz).
  final QuizData data;

  /// Shuffled subset for the current attempt (no duplicates).
  List<QuizQuestion> _sessionQuestions = const [];

  int _index = 0;
  final Map<String, int> _answers = {};
  bool _started = false;

  bool get hasStarted => _started;

  /// 0-based index of the current question in this attempt.
  int get currentIndex => _index;

  /// 1-based question number for UI ("Question 3 of 10").
  int get currentQuestionNumber =>
      _sessionQuestions.isEmpty ? 0 : _index + 1;

  int get totalQuestions => _sessionQuestions.isEmpty
      ? data.questionCount.clamp(0, data.questions.length)
      : _sessionQuestions.length;

  QuizQuestion get currentQuestion {
    if (_sessionQuestions.isEmpty) {
      throw StateError('Quiz has not started. Call startQuiz() first.');
    }
    return _sessionQuestions[_index];
  }

  List<QuizQuestion> get sessionQuestions =>
      List.unmodifiable(_sessionQuestions);

  /// Progress for the bar: Q1 → 1/N, …, last → 1.0 (100%).
  double get progress {
    if (totalQuestions == 0) return 0;
    return currentQuestionNumber / totalQuestions;
  }

  int? get selectedOptionIndex =>
      _sessionQuestions.isEmpty ? null : _answers[currentQuestion.id];

  bool get canGoNext => selectedOptionIndex != null;
  bool get canGoPrevious => _index > 0;
  bool get isLastQuestion =>
      _sessionQuestions.isNotEmpty && _index >= totalQuestions - 1;
  bool get isFirstQuestion => _index == 0;

  int get correctCount {
    var count = 0;
    for (final q in _sessionQuestions) {
      final selected = _answers[q.id];
      if (selected != null && selected == q.correctIndex) count++;
    }
    return count;
  }

  int get incorrectCount {
    var count = 0;
    for (final q in _sessionQuestions) {
      final selected = _answers[q.id];
      if (selected != null && selected != q.correctIndex) count++;
    }
    return count;
  }

  int get answeredCount => _answers.length;

  int get scorePercent {
    if (totalQuestions == 0) return 0;
    return ((correctCount / totalQuestions) * 100).round();
  }

  bool get passed => scorePercent >= data.passingScorePercent;

  String get timeSpentKey => 'quiz_time_spent_value';

  List<QuizAnswerReview> get reviews {
    return [
      for (var i = 0; i < _sessionQuestions.length; i++)
        QuizAnswerReview(
          questionNumber: i + 1,
          questionKey: _sessionQuestions[i].questionKey,
          userAnswerKey: _sessionQuestions[i].optionKeys[
              _answers[_sessionQuestions[i].id] ?? 0],
          correctAnswerKey: _sessionQuestions[i]
              .optionKeys[_sessionQuestions[i].correctIndex],
          isCorrect: (_answers[_sessionQuestions[i].id] ?? -1) ==
              _sessionQuestions[i].correctIndex,
        ),
    ];
  }

  /// Starts a new attempt: picks [data.questionCount] unique questions at random.
  void startQuiz({Random? random}) {
    final pool = List<QuizQuestion>.of(data.questions);
    final rng = random ?? Random();
    pool.shuffle(rng);

    final takeCount = data.questionCount.clamp(0, pool.length);
    _sessionQuestions = pool.take(takeCount).toList(growable: false);
    _index = 0;
    _answers.clear();
    _started = true;
    notifyListeners();
  }

  void selectOption(int optionIndex) {
    if (!_started || _sessionQuestions.isEmpty) return;
    _answers[currentQuestion.id] = optionIndex;
    notifyListeners();
  }

  void nextQuestion() {
    if (!canGoNext || isLastQuestion) return;
    _index++;
    notifyListeners();
  }

  void previousQuestion() {
    if (!canGoPrevious) return;
    _index--;
    notifyListeners();
  }

  void jumpToQuestion(int index) {
    if (_sessionQuestions.isEmpty) return;
    _index = index.clamp(0, totalQuestions - 1);
    notifyListeners();
  }

  /// Marks the attempt complete using answers already selected by the user.
  void completeQuiz() {
    notifyListeners();
  }
}
