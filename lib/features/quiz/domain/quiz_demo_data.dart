import 'package:elite_academy/features/quiz/domain/entities/quiz_data.dart';

/// Local question pool for the current course/test.
/// When an API exists, replace this with a repository that returns [QuizData].
class QuizDemoData {
  QuizDemoData._();

  static const QuizData demo = QuizData(
    titleKey: 'quiz_title_diff_rules',
    questionCount: 10,
    durationMinutes: 15,
    passingScorePercent: 70,
    retryNoteKey: 'quiz_retry_note',
    questions: [
      QuizQuestion(
        id: 'q1',
        questionKey: 'quiz_q1',
        optionKeys: ['quiz_q1_a', 'quiz_q1_b', 'quiz_q1_c', 'quiz_q1_d'],
        correctIndex: 1,
      ),
      QuizQuestion(
        id: 'q2',
        questionKey: 'quiz_q2',
        optionKeys: ['quiz_q2_a', 'quiz_q2_b', 'quiz_q2_c', 'quiz_q2_d'],
        correctIndex: 2,
      ),
      QuizQuestion(
        id: 'q3',
        questionKey: 'quiz_q3',
        optionKeys: ['quiz_q3_a', 'quiz_q3_b', 'quiz_q3_c', 'quiz_q3_d'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'q4',
        questionKey: 'quiz_q4',
        optionKeys: ['quiz_q4_a', 'quiz_q4_b', 'quiz_q4_c', 'quiz_q4_d'],
        correctIndex: 3,
      ),
      QuizQuestion(
        id: 'q5',
        questionKey: 'quiz_q5',
        optionKeys: ['quiz_q5_a', 'quiz_q5_b', 'quiz_q5_c', 'quiz_q5_d'],
        correctIndex: 1,
      ),
      QuizQuestion(
        id: 'q6',
        questionKey: 'quiz_q6',
        optionKeys: ['quiz_q6_a', 'quiz_q6_b', 'quiz_q6_c', 'quiz_q6_d'],
        correctIndex: 2,
      ),
      QuizQuestion(
        id: 'q7',
        questionKey: 'quiz_q7',
        optionKeys: ['quiz_q7_a', 'quiz_q7_b', 'quiz_q7_c', 'quiz_q7_d'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'q8',
        questionKey: 'quiz_q8',
        optionKeys: ['quiz_q8_a', 'quiz_q8_b', 'quiz_q8_c', 'quiz_q8_d'],
        correctIndex: 1,
      ),
      QuizQuestion(
        id: 'q9',
        questionKey: 'quiz_q9',
        optionKeys: ['quiz_q9_a', 'quiz_q9_b', 'quiz_q9_c', 'quiz_q9_d'],
        correctIndex: 3,
      ),
      QuizQuestion(
        id: 'q10',
        questionKey: 'quiz_q10',
        optionKeys: ['quiz_q10_a', 'quiz_q10_b', 'quiz_q10_c', 'quiz_q10_d'],
        correctIndex: 2,
      ),
      QuizQuestion(
        id: 'q11',
        questionKey: 'quiz_q11',
        optionKeys: ['quiz_q11_a', 'quiz_q11_b', 'quiz_q11_c', 'quiz_q11_d'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'q12',
        questionKey: 'quiz_q12',
        optionKeys: ['quiz_q12_a', 'quiz_q12_b', 'quiz_q12_c', 'quiz_q12_d'],
        correctIndex: 1,
      ),
      QuizQuestion(
        id: 'q13',
        questionKey: 'quiz_q13',
        optionKeys: ['quiz_q13_a', 'quiz_q13_b', 'quiz_q13_c', 'quiz_q13_d'],
        correctIndex: 2,
      ),
      QuizQuestion(
        id: 'q14',
        questionKey: 'quiz_q14',
        optionKeys: ['quiz_q14_a', 'quiz_q14_b', 'quiz_q14_c', 'quiz_q14_d'],
        correctIndex: 3,
      ),
      QuizQuestion(
        id: 'q15',
        questionKey: 'quiz_q15',
        optionKeys: ['quiz_q15_a', 'quiz_q15_b', 'quiz_q15_c', 'quiz_q15_d'],
        correctIndex: 1,
      ),
    ],
  );
}
