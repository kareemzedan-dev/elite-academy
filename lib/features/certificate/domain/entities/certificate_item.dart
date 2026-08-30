class CertificateItem {
  const CertificateItem({
    required this.id,
    required this.titleKey,
    required this.dateKey,
    required this.thumbnailAsset,
    required this.certificateAsset,
    required this.rating,
    required this.maxRating,
    required this.lecturesCount,
    required this.hoursCount,
    this.pdfUrl,
    this.grade,
  });

  final String id;
  final String titleKey;
  final String dateKey;
  final String thumbnailAsset;
  final String certificateAsset;
  final double rating;
  final double maxRating;
  final int lecturesCount;
  final int hoursCount;
  final String? pdfUrl;
  final double? grade;
}
