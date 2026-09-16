import 'package:elite_academy/features/quiz/data/models/quiz_attempt_model.dart';
import 'package:elite_academy/features/quiz/domain/entities/quiz_data.dart';

class QuizQuestionModel extends QuizQuestion {
  const QuizQuestionModel({
    required super.id,
    required super.questionKey,
    required super.optionKeys,
    super.correctIndex,
  });

  factory QuizQuestionModel.fromJson(Map<String, dynamic> json) {
    final choicesRaw = json['choices'] ?? json['options'] ?? const [];
    final choices = <String>[];
    if (choicesRaw is List) {
      for (final choice in choicesRaw) {
        choices.add(choice.toString());
      }
    }

    return QuizQuestionModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      questionKey: (json['text'] ?? json['question'] ?? '').toString(),
      optionKeys: choices,
    );
  }
}

class QuizModel extends QuizData {
  const QuizModel({
    required super.id,
    required super.titleKey,
    required super.questionCount,
    required super.durationMinutes,
    required super.passingScorePercent,
    required super.retryNoteKey,
    required super.questions,
    super.lastAttempt,
  });

  factory QuizModel.fromJson(Map<String, dynamic> json) {
    final questionsRaw = json['questions'];
    final parsed = <({int order, QuizQuestionModel question})>[];
    if (questionsRaw is List) {
      for (final item in questionsRaw) {
        if (item is Map) {
          final map = Map<String, dynamic>.from(item);
          parsed.add((
            order: _asInt(map['order']),
            question: QuizQuestionModel.fromJson(map),
          ));
        }
      }
    }
    parsed.sort((a, b) => a.order.compareTo(b.order));
    final questions = parsed.map((e) => e.question).toList(growable: false);

    final questionCount = _asInt(json['questionCount']);
    return QuizModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      titleKey: (json['title'] ?? '').toString(),
      questionCount: questionCount > 0 ? questionCount : questions.length,
      durationMinutes: _asInt(json['durationMinutes']),
      passingScorePercent: _asInt(json['passingScorePercent']),
      retryNoteKey: 'quiz_retry_note',
      questions: questions,
      lastAttempt: _pickAttempt(json),
    );
  }
}

QuizAttemptModel? _pickAttempt(Map<String, dynamic> json) {
  const keys = [
    'lastAttempt',
    'latestAttempt',
    'myAttempt',
    'attempt',
  ];
  for (final key in keys) {
    final value = json[key];
    if (value is Map) {
      return QuizAttemptModel.fromJson(Map<String, dynamic>.from(value));
    }
  }
  final list = json['attempts'];
  if (list is List && list.isNotEmpty) {
    final last = list.last;
    if (last is Map) {
      return QuizAttemptModel.fromJson(Map<String, dynamic>.from(last));
    }
  }
  return null;
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}
