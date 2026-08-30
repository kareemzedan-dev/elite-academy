import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/profile/domain/repositories/profile_repository.dart';

class ChangePasswordUseCase {
  ChangePasswordUseCase(this._repository);
  final ProfileRepository _repository;

  Future<Result<void>> call({
    required String currentPassword,
    required String newPassword,
  }) {
    return _repository.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }
}
