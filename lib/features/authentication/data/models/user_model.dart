import 'package:elite_academy/features/authentication/domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.fullName,
    required super.email,
    required super.role,
    super.phoneCountryCode,
    super.phoneNumber,
    super.avatarUrl,
    super.university,
    super.major,
    super.languagePreference,
    super.notifyOrderUpdates,
    super.notifyPromotions,
    super.referralCode,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      fullName: (json['fullName'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      role: (json['role'] ?? 'student').toString(),
      phoneCountryCode: json['phoneCountryCode']?.toString(),
      phoneNumber: json['phoneNumber']?.toString(),
      avatarUrl: json['avatarUrl']?.toString(),
      university: json['university']?.toString(),
      major: json['major']?.toString(),
      languagePreference: json['languagePreference']?.toString(),
      notifyOrderUpdates: json['notifyOrderUpdates'] as bool?,
      notifyPromotions: json['notifyPromotions'] as bool?,
      referralCode: json['referralCode']?.toString(),
    );
  }
}
