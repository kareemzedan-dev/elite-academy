import 'package:flutter/material.dart';
import 'package:elite_academy/features/authentication/domain/validators/auth_validators.dart';

class DeleteAccountViewModel extends ChangeNotifier {
  final passwordController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  bool isSubmitting = false;
  bool obscurePassword = true;

  String? validatePassword(String? value) => AuthValidators.password(value);

  void toggleObscure() {
    obscurePassword = !obscurePassword;
    notifyListeners();
  }

  Future<bool> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return false;
    isSubmitting = true;
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 500));
    isSubmitting = false;
    notifyListeners();
    return true;
  }

  @override
  void dispose() {
    passwordController.dispose();
    super.dispose();
  }
}
