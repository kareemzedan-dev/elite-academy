import 'dart:async';

import 'package:flutter/material.dart';

enum OtpFlow { register, resetPassword }

class OtpVerificationArgs {
  const OtpVerificationArgs({
    required this.email,
    required this.flow,
  });

  final String email;
  final OtpFlow flow;
}

class OtpViewModel extends ChangeNotifier {
  OtpViewModel({required this.email, required this.flow}) {
    _startTimer();
  }

  final String email;
  final OtpFlow flow;

  String code = '';
  bool isLoading = false;
  int secondsRemaining = 60;
  Timer? _timer;

  bool get canResend => secondsRemaining <= 0;

  void onCodeChanged(String value) {
    code = value;
    notifyListeners();
  }

  void _startTimer() {
    secondsRemaining = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsRemaining <= 0) {
        timer.cancel();
        notifyListeners();
        return;
      }
      secondsRemaining--;
      notifyListeners();
    });
  }

  Future<void> resend() async {
    if (!canResend) return;
    _startTimer();
    notifyListeners();
  }

  Future<bool> submit() async {
    if (code.length != 6) return false;
    isLoading = true;
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 500));
    isLoading = false;
    notifyListeners();
    return true;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
