import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/support/domain/entities/payment_settings_entity.dart';
import 'package:elite_academy/features/support/domain/repositories/support_repository.dart';

class GetPaymentSettingsUseCase {
  GetPaymentSettingsUseCase(this._repository);

  final SupportRepository _repository;

  Future<Result<PaymentSettingsEntity>> call() {
    return _repository.getPaymentSettings();
  }
}
