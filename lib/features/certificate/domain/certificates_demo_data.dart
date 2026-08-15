import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/features/certificate/domain/entities/certificate_item.dart';

class CertificatesDemoData {
  CertificatesDemoData._();

  static const List<CertificateItem> items = [
    CertificateItem(
      id: 'calc-1',
      titleKey: 'learning_course_calculus',
      dateKey: 'certificates_date_demo',
      thumbnailAsset: AssetsManager.courseThumbnail,
      certificateAsset: AssetsManager.certificateImage,
      rating: 5.0,
      maxRating: 4.8,
      lecturesCount: 24,
      hoursCount: 8,
    ),
    CertificateItem(
      id: 'research-1',
      titleKey: 'learning_course_research',
      dateKey: 'certificates_date_demo',
      thumbnailAsset: AssetsManager.courseImage1,
      certificateAsset: AssetsManager.certificateImage,
      rating: 5.0,
      maxRating: 4.8,
      lecturesCount: 24,
      hoursCount: 8,
    ),
  ];
}
