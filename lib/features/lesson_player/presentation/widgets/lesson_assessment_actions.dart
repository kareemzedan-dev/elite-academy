import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/storage/assessment_progress_store.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/secondary_button.dart';
import 'package:elite_academy/features/assignment/domain/entities/assignment_models.dart';
import 'package:elite_academy/features/lesson_player/domain/entities/lesson_player_data.dart';
import 'package:elite_academy/features/lesson_player/presentation/lesson_player_navigation.dart';

class LessonAssessmentActions extends StatefulWidget {
  const LessonAssessmentActions({
    super.key,
    required this.data,
    this.courseId,
    this.courseTitle,
  });

  final LessonPlayerData data;
  final String? courseId;
  final String? courseTitle;

  @override
  State<LessonAssessmentActions> createState() =>
      _LessonAssessmentActionsState();
}

class _LessonAssessmentActionsState extends State<LessonAssessmentActions> {
  bool? _quizPassed;
  AssignmentStatus? _assignmentStatus;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadProgress();
    });
  }

  Future<void> _loadProgress() async {
    if (!mounted) return;
    final store = context.read<AssessmentProgressStore>();
    final quizId = widget.data.quizId?.trim();
    final assignmentId = widget.data.assignmentId?.trim();
    final passed =
        quizId == null || quizId.isEmpty ? null : await store.quizPassed(quizId);
    final assignmentStatus = assignmentId == null || assignmentId.isEmpty
        ? null
        : await store.assignmentStatus(assignmentId);
    if (!mounted) return;
    setState(() {
      _quizPassed = passed;
      _assignmentStatus = assignmentStatus;
    });
  }

  @override
  Widget build(BuildContext context) {
    final quizTarget = lessonQuizNavTarget(widget.data);
    final assignmentTarget = lessonAssignmentNavTarget(widget.data);
    if (quizTarget == null && assignmentTarget == null) {
      return const SizedBox.shrink();
    }

    final quizLabel = _quizPassed == true
        ? 'quiz_view_result'
        : (_quizPassed == false ? 'quiz_retry' : 'quiz_start');
    final assignmentLabel =
        _assignmentStatus == null || _assignmentStatus == AssignmentStatus.upload
            ? 'course_home_item_assignment'
            : 'assignment_view_submission';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (quizTarget != null)
          PrimaryButton(
            label: context.tr(quizLabel),
            showForwardIcon: true,
            onPressed: () async {
              await openLessonQuiz(
                context: context,
                data: widget.data,
                courseId: widget.courseId,
                courseTitle: widget.courseTitle,
              );
              if (mounted) await _loadProgress();
            },
          ),
        if (quizTarget != null && assignmentTarget != null)
          SizedBox(height: AppSizes.h10),
        if (assignmentTarget != null)
          SecondaryButton(
            label: context.tr(assignmentLabel),
            onPressed: () async {
              await openLessonAssignment(
                context: context,
                data: widget.data,
              );
              if (mounted) await _loadProgress();
            },
          ),
      ],
    );
  }
}
