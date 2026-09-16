import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/features/chat/domain/chat_access.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('detects mapped instructor enrollment chat failures', () {
    expect(
      isInstructorEnrollmentChatFailure(
        const ForbiddenFailure(message: 'chat_instructor_enroll_required'),
      ),
      isTrue,
    );
    expect(
      isInstructorEnrollmentChatFailure(
        const ForbiddenFailure(
          message:
              'You must be enrolled in this course to message its instructor',
        ),
      ),
      isTrue,
    );
    expect(
      isInstructorEnrollmentChatFailure(
        const ForbiddenFailure(message: 'error_forbidden'),
      ),
      isFalse,
    );
  });
}
