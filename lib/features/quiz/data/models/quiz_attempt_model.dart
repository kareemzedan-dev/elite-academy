import 'package:elite_academy/features/quiz/domain/entities/quiz_data.dart';

class QuizAttemptAnswerModel extends QuizAttemptAnswerEntity {
  const QuizAttemptAnswerModel({
    required super.questionId,
    required super.selectedChoiceIndex,
    super.correctChoiceIndex,
    super.isCorrect,
  });

  factory QuizAttemptAnswerModel.fromJson(Map<String, dynamic> json) {
    final correct = json['correctChoiceIndex'] ?? json['correctIndex'];
    final isCorrectRaw = json['isCorrect'];
    return QuizAttemptAnswerModel(
      questionId: (json['questionId'] ?? json['_id'] ?? '').toString(),
      selectedChoiceIndex: _asInt(json['selectedChoiceIndex']),
      correctChoiceIndex: correct == null ? null : _asInt(correct),
      isCorrect: isCorrectRaw is bool ? isCorrectRaw : null,
    );
  }
}

class QuizAttemptModel extends QuizAttemptEntity {
  const QuizAttemptModel({
    required super.id,
    required super.quizId,
    required super.scorePercent,
    required super.correctCount,
    required super.wrongCount,
    required super.passed,
    super.timeSpentSeconds,
    super.attemptNumber,
    super.answers,
  });

  factory QuizAttemptModel.fromJson(Map<String, dynamic> json) {
    final answersRaw = json['answers'];
    final answers = <QuizAttemptAnswerModel>[];
    if (answersRaw is List) {
      for (final item in answersRaw) {
        if (item is Map) {
          answers.add(
            QuizAttemptAnswerModel.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return QuizAttemptModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      quizId: (json['quizId'] ?? '').toString(),
      scorePercent: _asInt(json['scorePercent']),
      correctCount: _asInt(json['correctCount']),
      wrongCount: _asInt(json['wrongCount']),
      passed: json['passed'] == true,
      timeSpentSeconds: _asIntOrNull(
        json['timeSpentSeconds'] ??
            json['timeSpent'] ??
            json['durationSeconds'] ??
            json['elapsedSeconds'],
      ),
      attemptNumber: _asInt(json['attemptNumber'] ?? 1),
      answers: answers,
    );
  }
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

int? _asIntOrNull(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}
