import 'package:flutter/services.dart';

class ReferralViewModel {
  const ReferralViewModel();

  String get codeKey => 'referral_code_value';
  int get successfulInvites => 3;

  Future<void> copyCode(String code) {
    return Clipboard.setData(ClipboardData(text: code));
  }

  void shareCode() {
    // Demo: hook up share sheet when backend is ready.
  }
}
