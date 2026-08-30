import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/utils/app_share.dart';

class CertificateState extends Equatable {
  const CertificateState({
    this.courseTitleKey = 'learning_course_calculus',
    this.pdfUrl,
    this.certificateId,
  });

  final String courseTitleKey;
  final String? pdfUrl;
  final String? certificateId;

  String get studentNameKey => 'certificate_student_name';

  @override
  List<Object?> get props => [courseTitleKey, pdfUrl, certificateId];
}

class CertificateCubit extends Cubit<CertificateState> {
  CertificateCubit({
    String? courseTitle,
    String? pdfUrl,
    String? certificateId,
  }) : super(
          CertificateState(
            courseTitleKey: courseTitle ?? 'learning_course_calculus',
            pdfUrl: pdfUrl,
            certificateId: certificateId,
          ),
        );

  void downloadPdf() {
    // PDF open is handled by screens that have a concrete URL.
  }

  Future<void> shareCertificate() {
    return AppShare.shareCertificate(
      courseTitle: state.courseTitleKey,
      pdfUrl: state.pdfUrl,
      certificateId: state.certificateId,
    );
  }
}
