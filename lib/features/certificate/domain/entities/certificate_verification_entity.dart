class CertificateVerificationEntity {
  const CertificateVerificationEntity({
    required this.valid,
    this.certificateNumber,
    this.studentName,
    this.courseTitle,
    this.grade,
    this.issuedAt,
  });

  final bool valid;
  final String? certificateNumber;
  final String? studentName;
  final String? courseTitle;
  final double? grade;
  final DateTime? issuedAt;
}
