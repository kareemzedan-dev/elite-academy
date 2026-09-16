import 'package:elite_academy/features/certificate/domain/entities/certificate_entity.dart';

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
    this.studentName,
    this.certificateNumber = '',
    this.issuedAt,
  });

  factory CertificateItem.fromEntity(CertificateEntity entity) {
    final date =
        '${entity.issuedAt.year}-${entity.issuedAt.month.toString().padLeft(2, '0')}-${entity.issuedAt.day.toString().padLeft(2, '0')}';
    return CertificateItem(
      id: entity.id,
      titleKey: entity.courseTitle ?? entity.certificateNumber,
      dateKey: date,
      thumbnailAsset: entity.courseThumbnailUrl?.trim() ?? '',
      certificateAsset: _previewAsset(entity.imageUrl) ?? '',
      rating: entity.ratingAvg > 0 ? entity.ratingAvg : 5.0,
      maxRating: 5.0,
      lecturesCount: entity.lecturesCount,
      hoursCount: entity.hoursCount,
      pdfUrl: entity.documentUrl,
      grade: entity.grade,
      studentName: entity.studentName,
      certificateNumber: entity.certificateNumber,
      issuedAt: entity.issuedAt,
    );
  }

  static String? _previewAsset(String? url) {
    final raw = url?.trim() ?? '';
    if (raw.isEmpty) return null;
    final path = raw.toLowerCase().split('?').first;
    const images = ['.png', '.jpg', '.jpeg', '.webp', '.gif', '.bmp'];
    if (images.any(path.endsWith)) return raw;
    return null;
  }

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
  final String? studentName;
  final String certificateNumber;
  final DateTime? issuedAt;
}
