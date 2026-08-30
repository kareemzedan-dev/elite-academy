import 'package:dio/dio.dart';
import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/authentication/domain/entities/user_entity.dart';
import 'package:elite_academy/features/profile/domain/repositories/profile_repository.dart';

class UploadAvatarUseCase {
  UploadAvatarUseCase(this._repository);

  final ProfileRepository _repository;

  Future<Result<UserEntity>> call({required FormData formData}) {
    return _repository.uploadAvatar(formData: formData);
  }
}
