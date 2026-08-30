class ReferralEntity {
  const ReferralEntity({
    required this.referralCode,
    required this.successfulInvites,
  });

  final String referralCode;
  final int successfulInvites;
}
