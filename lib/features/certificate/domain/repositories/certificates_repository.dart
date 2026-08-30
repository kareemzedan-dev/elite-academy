import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/certificate/domain/entities/certificate_entity.dart';
import 'package:elite_academy/features/certificate/domain/entities/certificate_verification_entity.dart';

abstract class CertificatesRepository {
  Future<Result<List<CertificateEntity>>> getCertificates();
  Future<Result<CertificateEntity>> getCertificate(String id);
  Future<Result<CertificateVerificationEntity>> verifyCertificate(
    String certificateNumber,
  );
}
