import 'package:flutter/material.dart';
import 'package:elite_academy/features/authentication/domain/validators/auth_validators.dart';

class ChangePasswordViewModel extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();
  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool isLoading = false;

  String? validateCurrent(String? value) => AuthValidators.password(value);

  String? validateNew(String? value) => AuthValidators.password(value);

  String? validateConfirm(String? value) => AuthValidators.confirmPassword(
        value,
        newPasswordController.text,
      );

  Future<bool> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return false;
    isLoading = true;
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 500));
    isLoading = false;
    notifyListeners();
    return true;
  }

  @override
  void dispose() {
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}
