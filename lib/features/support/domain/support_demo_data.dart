import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/features/support/domain/entities/support_models.dart';

class SupportDemoData {
  SupportDemoData._();

  static const List<FaqItem> faqs = [
    FaqItem(questionKey: 'faqs_q1', answerKey: 'faqs_a1'),
    FaqItem(questionKey: 'faqs_q2', answerKey: 'faqs_a2'),
    FaqItem(questionKey: 'faqs_q3', answerKey: 'faqs_a3'),
    FaqItem(questionKey: 'faqs_q4', answerKey: 'faqs_a4'),
    FaqItem(questionKey: 'faqs_q5', answerKey: 'faqs_a5'),
  ];

  static const List<LegalSection> termsSections = [
    LegalSection(titleKey: 'terms_s1_title', bodyKey: 'terms_s1_body'),
    LegalSection(titleKey: 'terms_s2_title', bodyKey: 'terms_s2_body'),
    LegalSection(titleKey: 'terms_s3_title', bodyKey: 'terms_s3_body'),
    LegalSection(titleKey: 'terms_s4_title', bodyKey: 'terms_s4_body'),
  ];

  static const List<LegalSection> privacySections = [
    LegalSection(titleKey: 'privacy_s1_title', bodyKey: 'privacy_s1_body'),
    LegalSection(titleKey: 'privacy_s2_title', bodyKey: 'privacy_s2_body'),
    LegalSection(titleKey: 'privacy_s3_title', bodyKey: 'privacy_s3_body'),
    LegalSection(titleKey: 'privacy_s4_title', bodyKey: 'privacy_s4_body'),
    LegalSection(titleKey: 'privacy_s5_title', bodyKey: 'privacy_s5_body'),
  ];

  static const List<ContactChannel> channels = [
    ContactChannel(
      titleKey: 'contact_call_us',
      subtitleKey: 'contact_phone_value',
      iconAsset: AssetsManager.phoneIcon,
    ),
    ContactChannel(
      titleKey: 'contact_whatsapp',
      subtitleKey: 'contact_whatsapp_subtitle',
      iconAsset: AssetsManager.whatsappIcon,
    ),
    ContactChannel(
      titleKey: 'contact_email',
      subtitleKey: 'contact_email_value',
      iconAsset: AssetsManager.contactMailIcon,
    ),
    ContactChannel(
      titleKey: 'contact_instagram',
      subtitleKey: 'contact_instagram_value',
      iconAsset: AssetsManager.instagramIcon,
    ),
  ];
}
