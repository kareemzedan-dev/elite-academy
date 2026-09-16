import 'package:elite_academy/features/assignment/domain/entities/assignment_models.dart';

class AssignmentModel {
  const AssignmentModel({
    required this.data,
    this.submissionId,
    this.status = AssignmentStatus.upload,
    this.file,
  });

  final AssignmentData data;
  final String? submissionId;
  final AssignmentStatus status;
  final AssignmentFile? file;

  factory AssignmentModel.fromJson(
    Map<String, dynamic> json, {
    Map<String, dynamic>? submission,
  }) {
    final due = json['dueDate']?.toString();
    final maxScore = (json['maxScore'] as num?)?.toInt() ?? 100;
    final course = json['course'];
    final courseMap =
        course is Map ? Map<String, dynamic>.from(course) : null;
    final sectionRef = (json['sectionRef'] ?? '').toString().trim();

    AssignmentStatus status = AssignmentStatus.upload;
    AssignmentFile? file;
    String? submissionId;
    int scorePercent = 0;
    String? teacherNotes;

    if (submission != null) {
      submissionId = (submission['_id'] ?? submission['id'])?.toString();
      final subStatus = (submission['status'] ?? '').toString();
      final score = (submission['score'] as num?)?.toDouble();
      teacherNotes = submission['instructorFeedback']?.toString();
      final fileName = submission['fileName']?.toString();
      final fileUrl = submission['fileUrl']?.toString();
      if (fileName != null || fileUrl != null) {
        file = AssignmentFile(name: fileName ?? 'submission', path: fileUrl);
      }
      final submittedAt = _formatDate(
        submission['submittedAt']?.toString(),
      );
      if (subStatus == 'graded' || score != null) {
        status = AssignmentStatus.graded;
        if (score != null && maxScore > 0) {
          scorePercent = ((score / maxScore) * 100).round();
        }
      } else {
        status = AssignmentStatus.submitted;
      }
      return AssignmentModel(
        data: AssignmentData(
          sectionTitleKey: sectionRef.isNotEmpty
              ? sectionRef
              : 'assignment_section_title',
          titleKey: (json['title'] ?? '').toString(),
          bodyKey: (json['description'] ?? '').toString(),
          deadline: _formatDate(due),
          maxPoints: maxScore,
          courseTitleKey: (courseMap?['title'] ?? '').toString(),
          teacherNotesKey: teacherNotes,
          scorePercent: scorePercent,
          submittedAtLabel: submittedAt.isEmpty ? null : submittedAt,
        ),
        submissionId: submissionId,
        status: status,
        file: file,
      );
    }

    return AssignmentModel(
      data: AssignmentData(
        sectionTitleKey: sectionRef.isNotEmpty
            ? sectionRef
            : 'assignment_section_title',
        titleKey: (json['title'] ?? '').toString(),
        bodyKey: (json['description'] ?? '').toString(),
        deadline: _formatDate(due),
        maxPoints: maxScore,
        courseTitleKey: (courseMap?['title'] ?? '').toString(),
        teacherNotesKey: teacherNotes,
        scorePercent: scorePercent,
      ),
      submissionId: submissionId,
      status: status,
      file: file,
    );
  }

  static String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    final dt = DateTime.tryParse(raw)?.toLocal();
    if (dt == null) return raw;
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }
}
