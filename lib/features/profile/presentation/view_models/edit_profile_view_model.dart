import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/features/authentication/domain/validators/auth_validators.dart';
import 'package:elite_academy/features/profile/domain/entities/profile_user.dart';
import 'package:elite_academy/features/profile/domain/profile_demo_data.dart';

class EditProfileViewModel extends ChangeNotifier {
  EditProfileViewModel({ProfileUser? user})
      : user = user ?? ProfileDemoData.user {
    nameController = TextEditingController(text: this.user.nameKey.tr());
    emailController = TextEditingController(text: this.user.emailKey.tr());
    phoneController = TextEditingController(text: this.user.phoneKey.tr());
    universityController =
        TextEditingController(text: this.user.universityKey.tr());
    specializationController =
        TextEditingController(text: this.user.specializationKey.tr());
  }

  final ProfileUser user;
  final formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController emailController;
  late final TextEditingController phoneController;
  late final TextEditingController universityController;
  late final TextEditingController specializationController;

  bool isSaving = false;

  String? validateName(String? value) => AuthValidators.fullName(value);

  String? validateEmail(String? value) => AuthValidators.email(value);

  String? validatePhone(String? value) => AuthValidators.phone(value);

  String? validateRequired(String? value) => AuthValidators.requiredField(value);

  Future<bool> save() async {
    if (!(formKey.currentState?.validate() ?? false)) return false;
    isSaving = true;
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 500));
    isSaving = false;
    notifyListeners();
    return true;
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    universityController.dispose();
    specializationController.dispose();
    super.dispose();
  }
}
