import 'package:elite_academy/features/support/data/models/contact_settings_model.dart';
import 'package:elite_academy/features/support/data/models/faq_model.dart';
import 'package:elite_academy/features/support/data/models/payment_settings_model.dart';
import 'package:elite_academy/features/support/data/models/static_page_model.dart';

abstract class SupportRemoteDataSource {
  Future<List<FaqModel>> getFaqs();

  Future<StaticPageModel> getStaticPage(String slug);

  Future<ContactSettingsModel> getContactSettings();

  Future<PaymentSettingsModel> getPaymentSettings();
}
