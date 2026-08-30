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
    final hours = json['workingHours'] ?? json['hours'];
    return ContactSettingsModel(
      phone: (json['phone'] ?? json['phoneNumber'])?.toString(),
      whatsapp: (json['whatsapp'] ?? json['whatsApp'])?.toString(),
      email: json['email']?.toString(),
      instagram: (json['instagram'] ?? socialMap?['instagram'])?.toString(),
      workingHours: hours?.toString(),
    );
  }
}
