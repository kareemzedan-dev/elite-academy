import 'package:flutter/material.dart';

class ForgotPasswordViewModel extends ChangeNotifier {
  final emailController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  bool isLoading = false;

  Future<String?> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return null;
    isLoading = true;
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 500));
    isLoading = false;
    notifyListeners();
    return emailController.text.trim();
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }
}
