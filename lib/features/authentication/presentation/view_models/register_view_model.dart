import 'package:flutter/material.dart';

class RegisterViewModel extends ChangeNotifier {
  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  bool acceptedTerms = false;
  bool isLoading = false;
  String? termsError;

  void toggleTerms(bool value) {
    acceptedTerms = value;
    termsError = null;
    notifyListeners();
  }

  Future<String?> submit() async {
    termsError = acceptedTerms ? null : 'validation_terms';
    notifyListeners();
    if (!(formKey.currentState?.validate() ?? false) || !acceptedTerms) {
      return null;
    }
    isLoading = true;
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 600));
    isLoading = false;
    notifyListeners();
    return emailController.text.trim();
  }

  @override
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}
