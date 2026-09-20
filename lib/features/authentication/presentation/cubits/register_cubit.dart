import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/features/authentication/domain/usecases/register_usecase.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/login_state.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/register_state.dart';

class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit({required RegisterUseCase registerUseCase})
      : _registerUseCase = registerUseCase,
        super(const RegisterState());

  final RegisterUseCase _registerUseCase;

  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  void setPhoneCountryCode(String code) {
    emit(state.copyWith(phoneCountryCode: code));
  }

  void toggleTerms(bool value) {
    emit(
      state.copyWith(
        acceptedTerms: value,
        clearTermsError: true,
      ),
    );
  }

  Future<String?> submit() async {
    final termsError = state.acceptedTerms ? null : 'validation_terms';
    emit(state.copyWith(termsError: termsError, clearTermsError: termsError == null));
    if (!(formKey.currentState?.validate() ?? false) || !state.acceptedTerms) {
      return null;
    }

    emit(state.copyWith(status: AuthStatus.loading, clearFailure: true));

    final phoneNumber = phoneController.text.trim();
    final hasPhone = phoneNumber.isNotEmpty;

    final result = await _registerUseCase(
      fullName: fullNameController.text.trim(),
      email: emailController.text.trim(),
      phoneCountryCode: hasPhone ? state.phoneCountryCode : null,
      phoneNumber: hasPhone ? phoneNumber : null,
      password: passwordController.text,
      confirmPassword: confirmPasswordController.text,
      agreedToTerms: state.acceptedTerms,
    );

    return result.fold(
      onFailure: (failure) {
        emit(state.copyWith(status: AuthStatus.error, failure: failure));
        return null;
      },
      onSuccess: (_) {
        final email = emailController.text.trim();
        emit(
          state.copyWith(
            status: AuthStatus.success,
            registeredEmail: email,
            clearFailure: true,
          ),
        );
        return email;
      },
    );
  }

  @override
  Future<void> close() {
    fullNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    return super.close();
  }
}
