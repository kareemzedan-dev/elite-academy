import 'package:flutter/foundation.dart';

class CertificateViewModel extends ChangeNotifier {
  String get studentNameKey => 'certificate_student_name';
  String get courseTitleKey => 'learning_course_calculus';

  void downloadPdf() {
    // Demo: hook up PDF export when backend is ready.
  }

  void shareCertificate() {
    // Demo: hook up share sheet when backend is ready.
  }
}
