enum OtpFlow { register, resetPassword }

class OtpVerificationArgs {
  const OtpVerificationArgs({
    required this.email,
    required this.flow,
    this.asGate = false,
    this.password,
  });

  final String email;
  final OtpFlow flow;

  /// When true, successful register OTP pops with `true` instead of resetting to home.
  final bool asGate;

  /// Registration password, kept only in memory so Sign Up can run the
  /// existing Login use case when verify-OTP does not return a JWT.
  final String? password;
}
