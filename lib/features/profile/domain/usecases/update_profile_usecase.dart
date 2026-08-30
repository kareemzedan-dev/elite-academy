import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/authentication/domain/entities/user_entity.dart';
import 'package:elite_academy/features/profile/domain/repositories/profile_repository.dart';

class UpdateProfileUseCase {
  UpdateProfileUseCase(this._repository);
  final ProfileRepository _repository;

  Future<Result<UserEntity>> call({
    String? fullName,
    String? phoneCountryCode,
    String? phoneNumber,
    String? university,
    String? major,
  }) {
    return _repository.updateProfile(
      fullName: fullName,
      phoneCountryCode: phoneCountryCode,
      phoneNumber: phoneNumber,
      university: university,
      major: major,
    );
  }
}
