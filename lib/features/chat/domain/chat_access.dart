import 'package:elite_academy/core/error/failures.dart';

/// Backend: "You must be enrolled in this course to message its instructor"
bool isInstructorEnrollmentChatFailure(Failure? failure) {
  if (failure == null) return false;
  final raw = failure.message.trim().toLowerCase();
  if (raw == 'chat_instructor_enroll_required') return true;
  return raw.contains('enrolled') &&
      (raw.contains('instructor') || raw.contains('message'));
}
