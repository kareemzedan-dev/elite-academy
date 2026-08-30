import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/certificate/domain/entities/certificate_entity.dart';
import 'package:elite_academy/features/certificate/domain/repositories/certificates_repository.dart';

class GetCertificateByIdUseCase {
  GetCertificateByIdUseCase(this._repository);

  final CertificatesRepository _repository;

  Future<Result<CertificateEntity>> call(String id) =>
      _repository.getCertificate(id);
}
