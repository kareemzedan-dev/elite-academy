import 'package:flutter/foundation.dart';
import 'package:elite_academy/features/services/domain/entities/service_item.dart';

class ServiceRequestViewModel extends ChangeNotifier {
  ServiceRequestViewModel({required this.service});

  final ServiceItem service;

  String description = '';
  String subject = '';
  String level = '';
  int sessions = 1;
  String? uploadedFileName;

  static const List<int> sessionOptions = [1, 2, 3, 4, 5, 6, 8, 10];

  bool get canSubmit {
    switch (service.formType) {
      case ServiceFormType.customQuote:
        return description.trim().isNotEmpty;
      case ServiceFormType.thesis:
        return description.trim().isNotEmpty;
      case ServiceFormType.lessons:
        return subject.trim().isNotEmpty && level.trim().isNotEmpty;
    }
  }

  void setDescription(String value) {
    description = value;
    notifyListeners();
  }

  void setSubject(String value) {
    subject = value;
    notifyListeners();
  }

  void setLevel(String value) {
    level = value;
    notifyListeners();
  }

  void setSessions(int value) {
    sessions = value;
    notifyListeners();
  }

  void pickDemoFile() {
    uploadedFileName = 'file_upload.png';
    notifyListeners();
  }

  void clearFile() {
    uploadedFileName = null;
    notifyListeners();
  }
}
