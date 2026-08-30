import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.phoneCountryCode,
    this.phoneNumber,
    this.avatarUrl,
    this.university,
    this.major,
    this.languagePreference,
    this.notifyOrderUpdates,
    this.notifyPromotions,
    this.referralCode,
  });

  final String id;
  final String fullName;
  final String email;
  final String role;
  final String? phoneCountryCode;
  final String? phoneNumber;
  final String? avatarUrl;
  final String? university;
  final String? major;
  final String? languagePreference;
  final bool? notifyOrderUpdates;
  final bool? notifyPromotions;
  final String? referralCode;

  UserEntity copyWith({
    String? id,
    String? fullName,
    String? email,
    String? role,
    String? phoneCountryCode,
    String? phoneNumber,
    String? avatarUrl,
    String? university,
    String? major,
    String? languagePreference,
    bool? notifyOrderUpdates,
    bool? notifyPromotions,
    String? referralCode,
  }) {
    return UserEntity(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      role: role ?? this.role,
      phoneCountryCode: phoneCountryCode ?? this.phoneCountryCode,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      university: university ?? this.university,
      major: major ?? this.major,
      languagePreference: languagePreference ?? this.languagePreference,
      notifyOrderUpdates: notifyOrderUpdates ?? this.notifyOrderUpdates,
      notifyPromotions: notifyPromotions ?? this.notifyPromotions,
      referralCode: referralCode ?? this.referralCode,
    );
  }

  @override
  List<Object?> get props => [
        id,
        fullName,
        email,
        role,
        phoneCountryCode,
        phoneNumber,
        avatarUrl,
        university,
        major,
        languagePreference,
        notifyOrderUpdates,
        notifyPromotions,
        referralCode,
      ];
}
