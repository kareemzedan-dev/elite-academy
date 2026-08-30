/// Instructor embedded on course detail (`instructorId` populated object).
class InstructorEntity {
  const InstructorEntity({
    required this.id,
    required this.fullName,
    this.title,
    this.avatarUrl,
    this.bio,
  });

  final String id;
  final String fullName;
  final String? title;
  final String? avatarUrl;
  final String? bio;
}
