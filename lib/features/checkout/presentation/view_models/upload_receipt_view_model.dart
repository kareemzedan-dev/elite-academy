import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class UploadReceiptViewModel extends ChangeNotifier {
  UploadReceiptViewModel({ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  XFile? _receipt;
  bool _isSubmitting = false;
  String? _errorKey;

  XFile? get receipt => _receipt;
  bool get hasReceipt => _receipt != null;
  bool get isSubmitting => _isSubmitting;
  String? get errorKey => _errorKey;
  bool get canSubmit => hasReceipt && !_isSubmitting;

  Future<void> pickReceipt() async {
    _errorKey = null;
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 2048,
      );
      if (file == null) return;
      _receipt = file;
      notifyListeners();
    } catch (_) {
      _errorKey = 'upload_receipt_pick_error';
      notifyListeners();
    }
  }

  void clearReceipt() {
    _receipt = null;
    notifyListeners();
  }

  Future<bool> submit() async {
    if (!canSubmit) return false;
    _isSubmitting = true;
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 600));
    _isSubmitting = false;
    notifyListeners();
    return true;
  }
}
