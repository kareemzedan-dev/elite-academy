import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/profile/domain/repositories/profile_repository.dart';

class DeleteAccountUseCase {
  DeleteAccountUseCase(this._repository);
  final ProfileRepository _repository;

  Future<Result<void>> call({required String password}) {
    return _repository.deleteAccount(password: password);
  }
}
