import 'package:flutter/foundation.dart';

enum AssignmentStatus { upload, submitted, graded }

class AssignmentFile {
  const AssignmentFile({
    required this.name,
    this.path,
  });

  final String name;
  final String? path;
}

class AssignmentData {
  const AssignmentData({
    required this.sectionTitleKey,
    required this.titleKey,
    required this.bodyKey,
    required this.deadline,
    required this.maxPoints,
    required this.courseTitleKey,
    this.teacherNotesKey,
    this.scorePercent = 80,
    this.passingPercent = 70,
  });

  final String sectionTitleKey;
  final String titleKey;
  final String bodyKey;
  final String deadline;
  final int maxPoints;
  final String courseTitleKey;
  final String? teacherNotesKey;
  final int scorePercent;
  final int passingPercent;
}

class AssignmentViewModel extends ChangeNotifier {
  AssignmentViewModel({
    required this.data,
    AssignmentStatus initialStatus = AssignmentStatus.upload,
    AssignmentFile? initialFile,
  })  : _status = initialStatus,
        _file = initialFile;

  final AssignmentData data;

  AssignmentStatus _status;
  AssignmentFile? _file;

  AssignmentStatus get status => _status;
  AssignmentFile? get file => _file;
  bool get canSubmit => _file != null && _status == AssignmentStatus.upload;

  void pickDemoFile() {
    _file = const AssignmentFile(name: 'حل_التمارين.pdf');
    if (_status == AssignmentStatus.submitted) {
      // Replacing keeps submitted until re-submit; UI returns to upload.
    }
    notifyListeners();
  }

  void clearFile() {
    _file = null;
    notifyListeners();
  }

  void startReplace() {
    _status = AssignmentStatus.upload;
    _file = null;
    notifyListeners();
  }

  void submit() {
    if (_file == null) return;
    _status = AssignmentStatus.submitted;
    notifyListeners();
  }

  void openGradedResult() {
    _status = AssignmentStatus.graded;
    notifyListeners();
  }

  void backToCourseHome(void Function() navigate) => navigate();
}
