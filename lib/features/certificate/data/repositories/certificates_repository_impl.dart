import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/features/certificate/data/datasources/certificates_remote_data_source.dart';
import 'package:elite_academy/features/certificate/domain/entities/certificate_entity.dart';
import 'package:elite_academy/features/certificate/domain/entities/certificate_verification_entity.dart';
import 'package:elite_academy/features/certificate/domain/repositories/certificates_repository.dart';

class CertificatesRepositoryImpl implements CertificatesRepository {
  CertificatesRepositoryImpl({required CertificatesRemoteDataSource remote})
      : _remote = remote;

  final CertificatesRemoteDataSource _remote;

  @override
  Future<Result<List<CertificateEntity>>> getCertificates() async {
    try {
      final items = await _remote.getCertificates();
      return Success(items);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<CertificateEntity>> getCertificate(String id) async {
    try {
      final item = await _remote.getCertificate(id);
      return Success(item);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<CertificateVerificationEntity>> verifyCertificate(
    String certificateNumber,
  ) async {
    try {
      final item = await _remote.verifyCertificate(certificateNumber);
      return Success(item);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }
}
