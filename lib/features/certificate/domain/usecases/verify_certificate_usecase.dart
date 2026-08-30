import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/certificate/domain/entities/certificate_verification_entity.dart';
import 'package:elite_academy/features/certificate/domain/repositories/certificates_repository.dart';

class VerifyCertificateUseCase {
  VerifyCertificateUseCase(this._repository);

  final CertificatesRepository _repository;

  Future<Result<CertificateVerificationEntity>> call(
    String certificateNumber,
  ) {
    return _repository.verifyCertificate(certificateNumber);
  }
}
