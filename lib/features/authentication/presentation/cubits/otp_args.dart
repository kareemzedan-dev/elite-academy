enum OtpFlow { register, resetPassword }

class OtpVerificationArgs {
  const OtpVerificationArgs({
    required this.email,
    required this.flow,
    this.asGate = false,
  });

  final String email;
  final OtpFlow flow;

  /// When true, successful register OTP pops with `true` instead of resetting to home.
  final bool asGate;
}
