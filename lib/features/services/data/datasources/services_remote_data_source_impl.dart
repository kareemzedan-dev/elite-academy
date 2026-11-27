import 'package:flutter/foundation.dart';
import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/core/network/api_constants.dart';
import 'package:elite_academy/features/services/data/datasources/services_remote_data_source.dart';
import 'package:elite_academy/features/services/data/models/service_model.dart';

class ServicesRemoteDataSourceImpl implements ServicesRemoteDataSource {
  ServicesRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<List<ServiceModel>> getServices({String? categoryId}) async {
    final query = {
      if (categoryId != null && categoryId.isNotEmpty) 'categoryId': categoryId,
    };
    final response = await _client.get(
      ApiConstants.guestServices,
      queryParameters: query,
    );
    final list = ApiClient.dataAsList(response);
    debugPrint(
      '[ServicesDebug] API raw list count=${list.length} '
      '(guest/services categoryId=$categoryId)',
    );
    for (final item in list) {
      if (item is Map) {
        debugPrint(
          '[ServicesDebug] API item id=${item['_id'] ?? item['id']} '
          'title=${item['title']} name=${item['name']}',
        );
      }
    }

    if (list.isNotEmpty) {
      final parsed = list
          .whereType<Map>()
          .map((e) => ServiceModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      debugPrint('[ServicesDebug] parsed services count=${parsed.length}');
      for (final s in parsed) {
        debugPrint(
          '[ServicesDebug] parsed id=${s.id} title="${s.titleKey}"',
        );
      }
      return parsed;
    }

    final studentResponse = await _client.get(
      ApiConstants.studentServices,
      queryParameters: query,
    );
    final studentList = ApiClient.dataAsList(studentResponse);
    debugPrint(
      '[ServicesDebug] guest empty — student/services count=${studentList.length}',
    );
    final parsed = studentList
        .whereType<Map>()
        .map((e) => ServiceModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    debugPrint('[ServicesDebug] parsed services count=${parsed.length}');
    return parsed;
  }

  @override
  Future<ServiceModel> getServiceById(String id) async {
    try {
      final response = await _client.get(ApiConstants.guestServiceById(id));
      final data = ApiClient.dataAsMap(response);
      debugPrint(
        '[ServicesDebug] getById guest keys=${data?.keys.toList()} '
        'id=${data?['_id'] ?? data?['id']}',
      );
      if (data != null &&
          data.isNotEmpty &&
          ((data['_id'] ?? data['id'] ?? data['title']) != null ||
              data['requestFormFieldsSchema'] != null ||
              data['service'] is Map)) {
        return ServiceModel.fromJson(data);
      }
    } catch (_) {
      // Fall through to student endpoint.
    }
    final response = await _client.get(ApiConstants.studentServiceById(id));
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    debugPrint(
      '[ServicesDebug] getById student keys=${data.keys.toList()} '
      'id=${data['_id'] ?? data['id']}',
    );
    return ServiceModel.fromJson(data);
  }
}
