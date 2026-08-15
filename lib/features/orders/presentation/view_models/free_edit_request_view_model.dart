import 'package:flutter/foundation.dart';

class FreeEditRequestViewModel extends ChangeNotifier {
  FreeEditRequestViewModel({this.freeEditsRemaining = 5});

  final int freeEditsRemaining;
  String _description = '';
  bool _submitting = false;

  String get description => _description;
  bool get submitting => _submitting;
  bool get canSubmit => _description.trim().isNotEmpty && !_submitting;

  void updateDescription(String value) {
    _description = value;
    notifyListeners();
  }

  Future<bool> submit() async {
    if (!canSubmit) return false;
    _submitting = true;
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 400));
    _submitting = false;
    notifyListeners();
    return true;
  }
}
