class PaymentSettingsEntity {
  const PaymentSettingsEntity({
    this.bankName,
    this.bankIban,
    this.bankBeneficiaryName,
    this.cliqHandle,
    this.zainCashHandle,
  });

  final String? bankName;
  final String? bankIban;
  final String? bankBeneficiaryName;
  final String? cliqHandle;
  final String? zainCashHandle;
}
