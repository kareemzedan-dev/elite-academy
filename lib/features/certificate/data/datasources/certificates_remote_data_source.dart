import 'package:elite_academy/features/certificate/data/models/certificate_model.dart';

abstract class CertificatesRemoteDataSource {
  Future<List<CertificateModel>> getCertificates();
  Future<CertificateModel> getCertificate(String id);
  Future<CertificateVerificationModel> verifyCertificate(
    String certificateNumber,
  );
}
