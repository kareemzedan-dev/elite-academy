import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/core/network/api_constants.dart';
import 'package:elite_academy/features/support/data/datasources/support_remote_data_source.dart';
import 'package:elite_academy/features/support/data/models/contact_settings_model.dart';
import 'package:elite_academy/features/support/data/models/faq_model.dart';
import 'package:elite_academy/features/support/data/models/payment_settings_model.dart';
import 'package:elite_academy/features/support/data/models/static_page_model.dart';

class SupportRemoteDataSourceImpl implements SupportRemoteDataSource {
  SupportRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<List<FaqModel>> getFaqs() async {
    final response = await _client.get(ApiConstants.guestFaqs);
    final list = ApiClient.dataAsList(response);
    return list
        .whereType<Map>()
        .map((e) => FaqModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  Future<StaticPageModel> getStaticPage(String slug) async {
    final response = await _client.get(ApiConstants.guestStaticPage(slug));
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    return StaticPageModel.fromJson(data, slug);
  }

  @override
  Future<ContactSettingsModel> getContactSettings() async {
    final response = await _client.get(ApiConstants.guestContactSettings);
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    return ContactSettingsModel.fromJson(data);
  }

  @override
  Future<PaymentSettingsModel> getPaymentSettings() async {
    final response = await _client.get(ApiConstants.guestPaymentSettings);
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    return PaymentSettingsModel.fromJson(data);
  }
}
