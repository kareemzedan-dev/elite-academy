import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:elite_academy/core/network/token_storage.dart';
import 'package:elite_academy/features/assignment/domain/entities/assignment_models.dart';

/// Remembers last quiz attempt / assignment submission ids.
///
/// Student GET quiz/assignment payloads do not include progress. After POST,
/// the returned ids are stored so GET-by-id can restore status on the next visit.
class AssessmentProgressStore {
  AssessmentProgressStore({TokenStorage? tokenStorage})
      : _tokenStorage = tokenStorage;

  final TokenStorage? _tokenStorage;

  Future<String?> quizAttemptId(String quizId) async {
    final prefs = await SharedPreferences.getInstance();
    return _nonEmpty(prefs.getString(await _quizAttemptKey(quizId)));
  }

  Future<bool?> quizPassed(String quizId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _quizPassedKey(quizId);
    if (!prefs.containsKey(key)) return null;
    return prefs.getBool(key);
  }

  Future<void> saveQuizAttempt({
    required String quizId,
    required String attemptId,
    required bool passed,
  }) async {
    if (quizId.isEmpty || attemptId.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(await _quizAttemptKey(quizId), attemptId);
    await prefs.setBool(await _quizPassedKey(quizId), passed);
  }

  Future<void> clearQuiz(String quizId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(await _quizAttemptKey(quizId));
    await prefs.remove(await _quizPassedKey(quizId));
  }

  Future<String?> assignmentSubmissionId(String assignmentId) async {
    final prefs = await SharedPreferences.getInstance();
    return _nonEmpty(prefs.getString(await _assignmentKey(assignmentId)));
  }

  Future<AssignmentStatus?> assignmentStatus(String assignmentId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(await _assignmentStatusKey(assignmentId));
    return switch (raw) {
      'graded' => AssignmentStatus.graded,
      'submitted' => AssignmentStatus.submitted,
      _ => null,
    };
  }

  Future<void> saveAssignmentSubmission({
    required String assignmentId,
    required String submissionId,
    required AssignmentStatus status,
  }) async {
    if (assignmentId.isEmpty || submissionId.isEmpty) return;
    if (status == AssignmentStatus.upload) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(await _assignmentKey(assignmentId), submissionId);
    await prefs.setString(
      await _assignmentStatusKey(assignmentId),
      status == AssignmentStatus.graded ? 'graded' : 'submitted',
    );
  }

  Future<void> clearAssignment(String assignmentId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(await _assignmentKey(assignmentId));
    await prefs.remove(await _assignmentStatusKey(assignmentId));
  }

  Future<String> _quizAttemptKey(String quizId) async =>
      'assessment.quiz.attempt.${await _scope()}.$quizId';

  Future<String> _quizPassedKey(String quizId) async =>
      'assessment.quiz.passed.${await _scope()}.$quizId';

  Future<String> _assignmentKey(String assignmentId) async =>
      'assessment.assignment.sub.${await _scope()}.$assignmentId';

  Future<String> _assignmentStatusKey(String assignmentId) async =>
      'assessment.assignment.status.${await _scope()}.$assignmentId';

  Future<String> _scope() async {
    final token = _tokenStorage?.token;
    if (token == null || token.isEmpty) return 'anon';
    return _userIdFromJwt(token) ?? 'session';
  }

  static String? _userIdFromJwt(String token) {
    try {
      final parts = token.split('.');
      if (parts.length < 2) return null;
      var payload = parts[1];
      final pad = (4 - payload.length % 4) % 4;
      payload = '$payload${'=' * pad}';
      final json = jsonDecode(utf8.decode(base64Url.decode(payload)));
      if (json is! Map) return null;
      final id = json['sub'] ?? json['_id'] ?? json['id'] ?? json['userId'];
      final value = id?.toString().trim() ?? '';
      return value.isEmpty ? null : value;
    } catch (_) {
      return null;
    }
  }

  static String? _nonEmpty(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }
}
