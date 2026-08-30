import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/support/domain/entities/contact_settings_entity.dart';
import 'package:elite_academy/features/support/domain/entities/faq_entity.dart';
import 'package:elite_academy/features/support/domain/entities/payment_settings_entity.dart';
import 'package:elite_academy/features/support/domain/entities/static_page_entity.dart';

abstract class SupportRepository {
  Future<Result<List<FaqEntity>>> getFaqs();

  Future<Result<StaticPageEntity>> getStaticPage(String slug);

  Future<Result<ContactSettingsEntity>> getContactSettings();

  Future<Result<PaymentSettingsEntity>> getPaymentSettings();
}
