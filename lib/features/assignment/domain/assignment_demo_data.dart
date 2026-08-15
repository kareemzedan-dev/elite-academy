import 'package:elite_academy/features/assignment/presentation/view_models/assignment_view_model.dart';

class AssignmentDemoData {
  AssignmentDemoData._();

  static const AssignmentData demo = AssignmentData(
    sectionTitleKey: 'assignment_section_title',
    titleKey: 'assignment_title',
    bodyKey: 'assignment_body',
    deadline: '15/08/2026',
    maxPoints: 100,
    courseTitleKey: 'learning_course_calculus',
    teacherNotesKey: 'assignment_teacher_notes',
    scorePercent: 80,
    passingPercent: 70,
  );
}
