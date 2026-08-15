import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/features/profile/domain/entities/profile_user.dart';

class ProfileDemoData {
  ProfileDemoData._();

  static const ProfileUser user = ProfileUser(
    nameKey: 'profile_user_name',
    emailKey: 'profile_user_email',
    phoneKey: 'profile_user_phone',
    universityKey: 'profile_university',
    specializationKey: 'profile_specialization',
    avatarAsset: AssetsManager.avatar,
  );

  static const List<String> specializations = [
    'profile_specialization',
  ];
}
