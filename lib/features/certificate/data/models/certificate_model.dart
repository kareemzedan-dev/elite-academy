import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/features/certificate/domain/entities/certificate_entity.dart';
import 'package:elite_academy/features/certificate/domain/entities/certificate_item.dart';
import 'package:elite_academy/features/certificate/domain/entities/certificate_verification_entity.dart';

class CertificateModel extends CertificateEntity {
  const CertificateModel({
    required super.id,
    required super.userId,
    required super.courseId,
    required super.certificateNumber,
    required super.issuedAt,
    super.pdfUrl,
    super.courseTitle,
    super.courseThumbnailUrl,
    super.ratingAvg,
    super.lecturesCount,
    super.hoursCount,
    super.grade,
  });

  factory CertificateModel.fromJson(Map<String, dynamic> json) {
    final courseJson = json['course'] ?? json['courseId'];
    String? courseTitle;
    String? thumbnailUrl;
    double ratingAvg = 0;
    int lecturesCount = 0;
    int hoursCount = 0;
    String courseId = '';

    if (courseJson is Map) {
      final map = Map<String, dynamic>.from(courseJson);
      courseId = (map['_id'] ?? map['id'] ?? '').toString();
      courseTitle = map['title']?.toString();
      thumbnailUrl = map['thumbnailUrl']?.toString();
      ratingAvg = _asDouble(map['ratingAvg']);
      final includes = map['includes'];
      if (includes is Map) {
        lecturesCount = _asInt(includes['lecturesCount']);
      }
    } else if (courseJson is String) {
      courseId = courseJson;
    }

    if (courseId.isEmpty) {
      courseId = (json['courseId'] ?? '').toString();
    }

    return CertificateModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      userId: _extractId(json['userId']),
      courseId: courseId,
      certificateNumber: (json['certificateNumber'] ?? '').toString(),
      issuedAt: _parseDateTime(json['issuedAt']) ??
          _parseDateTime(json['createdAt']) ??
          DateTime.now(),
      pdfUrl: _nullableUrl(json['pdfUrl']),
      courseTitle: courseTitle ?? json['courseTitle']?.toString(),
      courseThumbnailUrl: thumbnailUrl,
      ratingAvg: ratingAvg,
      lecturesCount: lecturesCount,
      hoursCount: hoursCount,
      grade: json['grade'] == null ? null : _asNullableDouble(json['grade']),
    );
  }

  static String _extractId(dynamic value) {
    if (value is Map) {
      return (value['_id'] ?? value['id'] ?? '').toString();
    }
    return (value ?? '').toString();
  }

  static String? _nullableUrl(dynamic value) {
    final raw = value?.toString().trim();
    if (raw == null || raw.isEmpty || raw.toLowerCase() == 'null') {
      return null;
    }
    return raw;
  }

  CertificateItem toItem() {
    final date =
        '${issuedAt.year}-${issuedAt.month.toString().padLeft(2, '0')}-${issuedAt.day.toString().padLeft(2, '0')}';
    return CertificateItem(
      id: id,
      titleKey: courseTitle ?? certificateNumber,
      dateKey: date,
      thumbnailAsset: courseThumbnailUrl?.trim() ?? '',
      certificateAsset: pdfUrl ?? AssetsManager.certificateImage,
      rating: ratingAvg > 0 ? ratingAvg : 5.0,
      maxRating: 5.0,
      lecturesCount: lecturesCount,
      hoursCount: hoursCount,
      pdfUrl: pdfUrl,
      grade: grade,
    );
  }
}

class CertificateVerificationModel extends CertificateVerificationEntity {
  const CertificateVerificationModel({
    required super.valid,
    super.certificateNumber,
    super.studentName,
    super.courseTitle,
    super.grade,
    super.issuedAt,
  });

  factory CertificateVerificationModel.fromJson(Map<String, dynamic> json) {
    return CertificateVerificationModel(
      valid: json['valid'] == true,
      certificateNumber: json['certificateNumber']?.toString(),
      studentName: json['studentName']?.toString(),
      courseTitle: json['courseTitle']?.toString(),
      grade: json['grade'] == null ? null : _asNullableDouble(json['grade']),
      issuedAt: _parseDateTime(json['issuedAt']),
    );
  }
}

double _asDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

double? _asNullableDouble(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

DateTime? _parseDateTime(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  return DateTime.tryParse(value.toString());
}
