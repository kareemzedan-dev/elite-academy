import 'package:elite_academy/core/storage/assessment_progress_store.dart';
import 'package:elite_academy/features/assignment/domain/entities/assignment_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('remembers quiz attempt and assignment submission ids', () async {
    final store = AssessmentProgressStore();

    await store.saveQuizAttempt(
      quizId: 'q1',
      attemptId: 'att1',
      passed: true,
    );
    await store.saveAssignmentSubmission(
      assignmentId: 'a1',
      submissionId: 's1',
      status: AssignmentStatus.submitted,
    );

    expect(await store.quizAttemptId('q1'), 'att1');
    expect(await store.quizPassed('q1'), isTrue);
    expect(await store.assignmentSubmissionId('a1'), 's1');
    expect(await store.assignmentStatus('a1'), AssignmentStatus.submitted);
  });
}
