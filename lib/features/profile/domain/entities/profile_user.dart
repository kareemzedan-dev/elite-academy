class ProfileUser {
  const ProfileUser({
    required this.nameKey,
    required this.emailKey,
    required this.phoneKey,
    required this.universityKey,
    required this.specializationKey,
    this.avatarSrc,
  });

  final String nameKey;
  final String emailKey;
  final String phoneKey;
  final String universityKey;
  final String specializationKey;
  final String? avatarSrc;
}
