import 'package:elite_academy/features/support/domain/entities/payment_settings_entity.dart';

class PaymentSettingsModel extends PaymentSettingsEntity {
  const PaymentSettingsModel({
    super.bankName,
    super.bankIban,
    super.bankBeneficiaryName,
    super.cliqHandle,
    super.zainCashHandle,
  });

  factory PaymentSettingsModel.fromJson(Map<String, dynamic> json) {
    return PaymentSettingsModel(
      bankName: json['bankName']?.toString(),
      bankIban: (json['bankIban'] ?? json['iban'])?.toString(),
      bankBeneficiaryName:
          (json['bankBeneficiaryName'] ?? json['beneficiaryName'])
              ?.toString(),
      cliqHandle: (json['cliqHandle'] ?? json['cliq'])?.toString(),
      zainCashHandle:
          (json['zainCashHandle'] ?? json['zainCash'])?.toString(),
    );
  }
}
