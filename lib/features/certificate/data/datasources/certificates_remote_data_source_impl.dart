import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/core/network/api_constants.dart';
import 'package:elite_academy/features/certificate/data/datasources/certificates_remote_data_source.dart';
import 'package:elite_academy/features/certificate/data/models/certificate_model.dart';

class CertificatesRemoteDataSourceImpl
    implements CertificatesRemoteDataSource {
  CertificatesRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<List<CertificateModel>> getCertificates() async {
    final response = await _client.get(ApiConstants.studentCertificates);
    // Contract: bare array in `data` (not paginated `{ items }`).
    final list = ApiClient.dataAsList(response);
    return list
        .whereType<Map>()
        .map((e) => CertificateModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  Future<CertificateModel> getCertificate(String id) async {
    final response =
        await _client.get(ApiConstants.studentCertificateById(id));
    final data = ApiClient.dataAsMap(response);
    if (data == null) {
      throw Exception('Invalid certificate response');
    }
    return CertificateModel.fromJson(data);
  }

  @override
  Future<CertificateVerificationModel> verifyCertificate(
    String certificateNumber,
  ) async {
    final response = await _client.get(
      ApiConstants.guestCertificateVerify,
      queryParameters: {'certificateNumber': certificateNumber},
    );
    final data = ApiClient.dataAsMap(response);
    if (data == null) {
      throw Exception('Invalid certificate verification response');
    }
    return CertificateVerificationModel.fromJson(data);
  }
}
