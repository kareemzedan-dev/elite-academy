import 'package:elite_academy/features/support/domain/entities/payment_settings_entity.dart';

class PaymentSettingsModel extends PaymentSettingsEntity {
  const PaymentSettingsModel({
    super.banks,
    super.methods,
    super.bankName,
    super.bankIban,
    super.bankBeneficiaryName,
    super.cliqHandle,
    super.zainCashHandle,
  });

  factory PaymentSettingsModel.fromJson(Map<String, dynamic> json) {
    final banks = _mapList(json['banks'])
        .map(_parseBank)
        .where((b) => b.iban.isNotEmpty || b.bankName.isNotEmpty)
        .toList();

    final methods = _mapList(
      json['paymentMethods'] ?? json['methods'],
    ).map(_parseMethod).where((m) => m.name.trim().isNotEmpty).toList();

    return PaymentSettingsModel(
      banks: banks,
      methods: methods,
      bankName: json['bankName']?.toString(),
      bankIban: (json['bankIban'] ?? json['iban'])?.toString(),
      bankBeneficiaryName:
          (json['bankBeneficiaryName'] ?? json['beneficiaryName'])?.toString(),
      cliqHandle: (json['cliqHandle'] ?? json['cliq'])?.toString(),
      zainCashHandle: (json['zainCashHandle'] ?? json['zainCash'])?.toString(),
    );
  }

  static List<Map<String, dynamic>> _mapList(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static PaymentBankAccount _parseBank(Map<String, dynamic> json) {
    return PaymentBankAccount(
      id:
          json['_id']?.toString() ??
          json['id']?.toString() ??
          json['bankIban']?.toString() ??
          json['iban']?.toString() ??
          '',
      bankName: (json['bankName'] ?? json['name'])?.toString() ?? '',
      iban: (json['bankIban'] ?? json['iban'])?.toString() ?? '',
      beneficiaryName:
          (json['bankBeneficiaryName'] ?? json['beneficiaryName'])
              ?.toString() ??
          '',
    );
  }

  static PaymentMethodOption _parseMethod(Map<String, dynamic> json) {
    final fields = _mapList(json['fields'])
        .map(
          (f) => PaymentMethodField(
            key: (f['key'] ?? f['name'] ?? '').toString(),
            value: (f['value'] ?? '').toString(),
          ),
        )
        .where((f) => f.value.trim().isNotEmpty)
        .toList();

    return PaymentMethodOption(
      name: (json['name'] ?? json['title'] ?? '').toString(),
      value: (json['value'] ?? json['handle'] ?? '').toString(),
      fields: fields,
    );
  }
}
