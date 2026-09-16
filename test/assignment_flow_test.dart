import 'dart:io';

import 'package:dio/dio.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/assignment/data/models/assignment_model.dart';
import 'package:elite_academy/features/assignment/domain/entities/assignment_models.dart';
import 'package:elite_academy/features/assignment/domain/repositories/assignment_repository.dart';
import 'package:elite_academy/features/assignment/domain/usecases/get_assignment_usecase.dart';
import 'package:elite_academy/features/assignment/domain/usecases/submit_assignment_usecase.dart';
import 'package:elite_academy/features/assignment/presentation/cubits/assignment_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAssignmentRepository implements AssignmentRepository {
  int submitCount = 0;

  @override
  Future<Result<AssignmentModel>> getAssignment(String id) async {
    return Success(
      AssignmentModel(
        data: const AssignmentData(
          sectionTitleKey: 'Limits',
          titleKey: 'Homework',
          bodyKey: 'Upload a PDF',
          deadline: '01/01/2026',
          maxPoints: 100,
          courseTitleKey: 'Calculus',
        ),
      ),
    );
  }

  @override
  Future<Result<AssignmentModel>> getSubmission(String submissionId) async {
    return const Err(UnknownFailure(message: 'unused'));
  }

  @override
  Future<Result<AssignmentModel>> submitAssignment({
    required String id,
    required FormData formData,
  }) async {
    submitCount++;
    await Future<void>.delayed(const Duration(milliseconds: 40));
    return Success(
      AssignmentModel.fromJson(
        {
          '_id': id,
          'title': 'Homework',
          'description': 'Upload a PDF',
          'maxScore': 100,
          'sectionRef': 'Limits',
        },
        submission: {
          '_id': 'sub1',
          'status': 'pending_review',
          'fileName': 'hw.pdf',
          'fileUrl': '/uploads/hw.pdf',
        },
      ),
    );
  }
}

class _TestAssignmentCubit extends AssignmentCubit {
  _TestAssignmentCubit({
    required super.getAssignmentUseCase,
    required super.submitAssignmentUseCase,
    required super.assignmentId,
  });

  void seedReadyFile(String path) {
    emit(
      state.copyWith(
        loadStatus: AssignmentLoadStatus.loaded,
        status: AssignmentStatus.upload,
        file: AssignmentFile(name: 'hw.pdf', path: path),
      ),
    );
  }
}

void main() {
  test('submission without pending_review status still counts as submitted', () {
    final model = AssignmentModel.fromJson(
      {
        '_id': 'a1',
        'title': 'Paper',
        'description': 'Write',
        'maxScore': 100,
      },
      submission: {
        '_id': 's1',
        'fileName': 'hw.pdf',
        'fileUrl': '/uploads/hw.pdf',
        'submittedAt': '2026-02-01T00:00:00.000Z',
      },
    );

    expect(model.status, AssignmentStatus.submitted);
    expect(model.file?.name, 'hw.pdf');
    expect(model.data.submittedAtLabel, isNotEmpty);
  });

  test('parses sectionRef, submissions list, and graded score', () {
    final model = AssignmentModel.fromJson(
      {
        '_id': 'a1',
        'title': 'Paper',
        'description': 'Write',
        'maxScore': 50,
        'sectionRef': 'Section 2',
        'dueDate': '2026-02-01T00:00:00.000Z',
      },
      submission: {
        '_id': 's9',
        'status': 'graded',
        'score': 40,
        'instructorFeedback': 'Good',
        'fileName': 'paper.pdf',
        'fileUrl': '/uploads/paper.pdf',
      },
    );

    expect(model.data.sectionTitleKey, 'Section 2');
    expect(model.status, AssignmentStatus.graded);
    expect(model.data.scorePercent, 80);
    expect(model.data.teacherNotesKey, 'Good');
  });

  test('submit posts only once while a request is in flight', () async {
    final repo = _FakeAssignmentRepository();
    final temp = File('${Directory.systemTemp.path}/elite_hw.pdf')
      ..writeAsBytesSync(const [1, 2, 3]);
    final cubit = _TestAssignmentCubit(
      getAssignmentUseCase: GetAssignmentUseCase(repo),
      submitAssignmentUseCase: SubmitAssignmentUseCase(repo),
      assignmentId: 'a1',
    );
    cubit.seedReadyFile(temp.path);

    final first = cubit.submit();
    final second = cubit.submit();
    await Future.wait([first, second]);

    expect(repo.submitCount, 1);
    expect(cubit.state.status, AssignmentStatus.submitted);

    await cubit.close();
  });
}
