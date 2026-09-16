import 'package:elite_academy/features/support/domain/entities/contact_settings_entity.dart';

class ContactSettingsModel extends ContactSettingsEntity {
  const ContactSettingsModel({
    super.phone,
    super.whatsapp,
    super.email,
    super.instagram,
    super.workingHours,
  });

  factory ContactSettingsModel.fromJson(Map<String, dynamic> json) {
    final social = json['social'];
    final socialMap = social is Map ? Map<String, dynamic>.from(social) : null;
    return ContactSettingsModel(
      phone: _text(
        json['contactPhone'] ?? json['phone'] ?? json['phoneNumber'],
      ),
      whatsapp: _text(
        json['contactWhatsapp'] ?? json['whatsapp'] ?? json['whatsApp'],
      ),
      email: _text(json['contactEmail'] ?? json['email']),
      instagram: _instagram(json, socialMap),
      workingHours: _text(
        json['workingHoursText'] ?? json['workingHours'] ?? json['hours'],
      ),
    );
  }

  static String? _instagram(
    Map<String, dynamic> json,
    Map<String, dynamic>? socialMap,
  ) {
    final fromLink = _socialLinkUrl(json['socialLinks'], 'instagram');
    if (fromLink != null) return fromLink;
    return _text(
      json['socialHandle'] ?? json['instagram'] ?? socialMap?['instagram'],
    );
  }

  static String? _socialLinkUrl(dynamic links, String network) {
    if (links is! List) return null;
    for (final item in links) {
      if (item is! Map) continue;
      final map = Map<String, dynamic>.from(item);
      if (map['isActive'] == false) continue;
      final icon = (map['icon'] ?? '').toString().toLowerCase();
      final label = (map['label'] ?? '').toString().toLowerCase();
      final url = _text(map['url']);
      if (url == null) continue;
      if (icon == network ||
          label.contains(network) ||
          url.toLowerCase().contains('$network.com')) {
        return url;
      }
    }
    return null;
  }

  static String? _text(dynamic value) {
    final raw = value?.toString().trim() ?? '';
    if (raw.isEmpty || raw.toLowerCase() == 'null') return null;
    return raw;
  }
}
