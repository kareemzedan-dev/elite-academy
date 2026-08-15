import 'package:easy_localization/easy_localization.dart';

class AuthValidators {
  AuthValidators._();

  static String? requiredField(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'validation_required'.tr();
    }
    return null;
  }

  static String? email(String? value) {
    final requiredError = requiredField(value);
    if (requiredError != null) return requiredError;
    final emailRegex = RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[\w\-]{2,}$');
    if (!emailRegex.hasMatch(value!.trim())) {
      return 'validation_email'.tr();
    }
    return null;
  }

  static String? password(String? value) {
    final requiredError = requiredField(value);
    if (requiredError != null) return requiredError;
    if (value!.length < 6) {
      return 'validation_password_length'.tr();
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    final requiredError = requiredField(value);
    if (requiredError != null) return requiredError;
    if (value != password) {
      return 'validation_password_mismatch'.tr();
    }
    return null;
  }

  static String? phone(String? value) {
    final requiredError = requiredField(value);
    if (requiredError != null) return requiredError;
    final digits = value!.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 9 || digits.length > 10) {
      return 'validation_phone'.tr();
    }
    return null;
  }

  static String? fullName(String? value) {
    final requiredError = requiredField(value);
    if (requiredError != null) return requiredError;
    if (value!.trim().length < 3) {
      return 'validation_name'.tr();
    }
    return null;
  }

  static String? otp(String value, {int length = 6}) {
    if (value.length != length) {
      return 'validation_otp'.tr();
    }
    return null;
  }
}
