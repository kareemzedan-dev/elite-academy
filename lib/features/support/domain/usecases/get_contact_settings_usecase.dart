import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/support/domain/entities/contact_settings_entity.dart';
import 'package:elite_academy/features/support/domain/repositories/support_repository.dart';

class GetContactSettingsUseCase {
  GetContactSettingsUseCase(this._repository);
  final SupportRepository _repository;

  Future<Result<ContactSettingsEntity>> call() {
    return _repository.getContactSettings();
  }
}
