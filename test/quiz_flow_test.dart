import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/quiz/data/models/quiz_attempt_model.dart';
import 'package:elite_academy/features/quiz/data/models/quiz_model.dart';
import 'package:elite_academy/features/quiz/domain/entities/quiz_data.dart';
import 'package:elite_academy/features/quiz/domain/repositories/quiz_repository.dart';
import 'package:elite_academy/features/quiz/domain/usecases/get_quiz_attempt_usecase.dart';
import 'package:elite_academy/features/quiz/domain/usecases/get_quiz_usecase.dart';
import 'package:elite_academy/features/quiz/domain/usecases/submit_quiz_attempt_usecase.dart';
import 'package:elite_academy/features/quiz/presentation/cubits/quiz_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeQuizRepository implements QuizRepository {
  int submitCount = 0;
  QuizData? quiz;

  @override
  Future<Result<QuizData>> getQuiz(String id) async {
    final data = quiz;
    if (data == null) {
      return const Err(UnknownFailure(message: 'unused'));
    }
    return Success(data);
  }

  @override
  Future<Result<QuizAttemptEntity>> getAttempt(String attemptId) async {
    return const Err(UnknownFailure(message: 'unused'));
  }

  @override
  Future<Result<QuizAttemptEntity>> submitAttempt({
    required String quizId,
    required List<({String questionId, int selectedChoiceIndex})> answers,
  }) async {
    submitCount++;
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(answers.single.questionId, 'qq1');
    expect(answers.single.selectedChoiceIndex, 1);
    return const Success(
      QuizAttemptEntity(
        id: 'att1',
        quizId: 'q1',
        scorePercent: 100,
        correctCount: 1,
        wrongCount: 0,
        passed: true,
        answers: [
          QuizAttemptAnswerEntity(
            questionId: 'qq1',
            selectedChoiceIndex: 1,
          ),
        ],
      ),
    );
  }
}

void main() {
  test('parses lastAttempt nested on GET quiz payload', () {
    final quiz = QuizModel.fromJson({
      '_id': 'q1',
      'title': 'Quiz',
      'questionCount': 1,
      'durationMinutes': 10,
      'passingScorePercent': 70,
      'questions': [
        {'_id': 'qq1', 'text': '2+2?', 'choices': ['3', '4'], 'order': 1},
      ],
      'lastAttempt': {
        '_id': 'att1',
        'quizId': 'q1',
        'scorePercent': 100,
        'correctCount': 1,
        'wrongCount': 0,
        'passed': true,
      },
    });
    expect(quiz.lastAttempt?.id, 'att1');
    expect(quiz.lastAttempt?.passed, isTrue);
  });

  test('load restores passed attempt instead of a fresh start', () async {
    final repo = _FakeQuizRepository();
    repo.quiz = QuizData(
      id: 'q1',
      titleKey: 'Quiz',
      questionCount: 1,
      durationMinutes: 10,
      passingScorePercent: 70,
      retryNoteKey: 'quiz_retry_note',
      questions: const [
        QuizQuestion(
          id: 'qq1',
          questionKey: '2+2?',
          optionKeys: ['3', '4'],
        ),
      ],
      lastAttempt: const QuizAttemptEntity(
        id: 'att1',
        quizId: 'q1',
        scorePercent: 100,
        correctCount: 1,
        wrongCount: 0,
        passed: true,
        answers: [
          QuizAttemptAnswerEntity(
            questionId: 'qq1',
            selectedChoiceIndex: 1,
          ),
        ],
      ),
    );
    final cubit = QuizCubit(
      getQuizUseCase: GetQuizUseCase(repo),
      submitQuizAttemptUseCase: SubmitQuizAttemptUseCase(repo),
      getQuizAttemptUseCase: GetQuizAttemptUseCase(repo),
      quizId: 'q1',
    );

    await cubit.load();

    expect(cubit.state.attempt?.id, 'att1');
    expect(cubit.state.passed, isTrue);
    expect(cubit.state.started, isFalse);
    expect(cubit.state.answers['qq1'], 1);

    await cubit.close();
  });

  test('GET quiz questions ignore leaked correctChoiceIndex', () {
    final question = QuizQuestionModel.fromJson({
      '_id': 'qq1',
      'text': '2+2?',
      'choices': ['3', '4'],
      'order': 1,
      'correctChoiceIndex': 1,
    });
    expect(question.hasCorrectAnswer, isFalse);
    expect(question.optionKeys, ['3', '4']);
  });

  test('completeQuiz posts once and keeps selected answers', () async {
    final repo = _FakeQuizRepository();
    final cubit = QuizCubit(
      getQuizUseCase: GetQuizUseCase(repo),
      submitQuizAttemptUseCase: SubmitQuizAttemptUseCase(repo),
      getQuizAttemptUseCase: GetQuizAttemptUseCase(repo),
      quizId: 'q1',
      data: const QuizData(
        id: 'q1',
        titleKey: 'Quiz',
        questionCount: 1,
        durationMinutes: 10,
        passingScorePercent: 70,
        retryNoteKey: 'quiz_retry_note',
        questions: [
          QuizQuestion(
            id: 'qq1',
            questionKey: '2+2?',
            optionKeys: ['3', '4'],
          ),
        ],
      ),
    );

    cubit.startQuiz();
    cubit.selectOption(1);

    final first = cubit.completeQuiz();
    final second = cubit.completeQuiz();
    final results = await Future.wait([first, second]);

    expect(results.where((ok) => ok).length, 1);
    expect(repo.submitCount, 1);
    expect(cubit.state.attempt?.id, 'att1');
    expect(cubit.state.answers['qq1'], 1);

    final third = await cubit.completeQuiz();
    expect(third, isTrue);
    expect(repo.submitCount, 1);

    await cubit.close();
  });

  test('review stays neutral when attempt has no correctness fields', () {
    const state = QuizState(
      sessionQuestions: [
        QuizQuestion(
          id: 'qq1',
          questionKey: '2+2?',
          optionKeys: ['3', '4'],
        ),
      ],
      answers: {'qq1': 1},
      attempt: QuizAttemptEntity(
        id: 'att1',
        quizId: 'q1',
        scorePercent: 100,
        correctCount: 1,
        wrongCount: 0,
        passed: true,
        answers: [
          QuizAttemptAnswerEntity(
            questionId: 'qq1',
            selectedChoiceIndex: 1,
          ),
        ],
      ),
    );

    expect(state.reviews.single.isCorrect, isNull);
    expect(state.reviews.single.correctAnswerKey, isEmpty);
    expect(state.reviews.single.userAnswerKey, '4');
  });

  test('result stats use attempt counts and live elapsed, not dummy time', () {
    const failed = QuizState(
      data: QuizData(
        id: 'q1',
        titleKey: 'Quiz',
        questionCount: 3,
        durationMinutes: 10,
        passingScorePercent: 70,
        retryNoteKey: 'quiz_retry_note',
        questions: [],
      ),
      attempt: QuizAttemptEntity(
        id: 'att1',
        quizId: 'q1',
        scorePercent: 0,
        correctCount: 0,
        wrongCount: 3,
        passed: false,
        timeSpentSeconds: 46,
      ),
      elapsedSeconds: 99,
    );

    expect(failed.scorePercent, 0);
    expect(failed.passed, isFalse);
    expect(failed.correctCount, 0);
    expect(failed.incorrectCount, 3);
    expect(failed.totalQuestions, 3);
    expect(failed.timeSpentSeconds, 46);
    expect(failed.timeSpentDisplay, '0:46');

    const noServerTime = QuizState(elapsedSeconds: 125);
    expect(noServerTime.timeSpentSeconds, 125);
    expect(noServerTime.timeSpentDisplay, '2:05');

    const missing = QuizState();
    expect(missing.timeSpentSeconds, isNull);
    expect(missing.timeSpentDisplay, '—');
  });

  test('parses attempt timeSpentSeconds from API aliases', () {
    final attempt = QuizAttemptModel.fromJson({
      '_id': 'a1',
      'quizId': 'q1',
      'scorePercent': 0,
      'correctCount': 0,
      'wrongCount': 3,
      'passed': false,
      'timeSpent': 46,
    });
    expect(attempt.timeSpentSeconds, 46);
  });
}
