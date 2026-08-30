class CertificateEntity {
  const CertificateEntity({
    required this.id,
    required this.userId,
    required this.courseId,
    required this.certificateNumber,
    required this.issuedAt,
    this.pdfUrl,
    this.courseTitle,
    this.courseThumbnailUrl,
    this.ratingAvg = 0,
    this.lecturesCount = 0,
    this.hoursCount = 0,
    this.grade,
  });

  final String id;
  final String userId;
  final String courseId;
  final String certificateNumber;
  final DateTime issuedAt;
  final String? pdfUrl;
  final String? courseTitle;
  final String? courseThumbnailUrl;
  final double ratingAvg;
  final int lecturesCount;
  final int hoursCount;
  final double? grade;
}
