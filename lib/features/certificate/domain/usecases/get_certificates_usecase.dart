import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/certificate/domain/entities/certificate_entity.dart';
import 'package:elite_academy/features/certificate/domain/repositories/certificates_repository.dart';

class GetCertificatesUseCase {
  GetCertificatesUseCase(this._repository);

  final CertificatesRepository _repository;

  Future<Result<List<CertificateEntity>>> call() =>
      _repository.getCertificates();
}
