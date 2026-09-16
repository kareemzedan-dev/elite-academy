class PaymentBankAccount {
  const PaymentBankAccount({
    required this.id,
    required this.bankName,
    required this.iban,
    required this.beneficiaryName,
  });

  final String id;
  final String bankName;
  final String iban;
  final String beneficiaryName;
}

class PaymentMethodField {
  const PaymentMethodField({required this.key, required this.value});

  final String key;
  final String value;
}

class PaymentMethodOption {
  const PaymentMethodOption({
    required this.name,
    required this.value,
    this.fields = const [],
  });

  final String name;
  final String value;
  final List<PaymentMethodField> fields;
}

class PaymentSettingsEntity {
  const PaymentSettingsEntity({
    this.banks = const [],
    this.methods = const [],
    this.bankName,
    this.bankIban,
    this.bankBeneficiaryName,
    this.cliqHandle,
    this.zainCashHandle,
  });

  final List<PaymentBankAccount> banks;
  final List<PaymentMethodOption> methods;

  /// Legacy flat fields (older API shape).
  final String? bankName;
  final String? bankIban;
  final String? bankBeneficiaryName;
  final String? cliqHandle;
  final String? zainCashHandle;
}
