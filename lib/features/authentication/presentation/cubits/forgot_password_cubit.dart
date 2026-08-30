import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/features/authentication/domain/usecases/forgot_password_usecase.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/auth_form_states.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/login_state.dart';

class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit({required ForgotPasswordUseCase forgotPasswordUseCase})
      : _forgotPasswordUseCase = forgotPasswordUseCase,
        super(const ForgotPasswordState());

  final ForgotPasswordUseCase _forgotPasswordUseCase;
  final emailController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  Future<String?> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return null;
    emit(state.copyWith(status: AuthStatus.loading, clearFailure: true));

    final email = emailController.text.trim();
    final result = await _forgotPasswordUseCase(email: email);

    return result.fold(
      onFailure: (failure) {
        emit(state.copyWith(status: AuthStatus.error, failure: failure));
        return null;
      },
      onSuccess: (_) {
        emit(
          state.copyWith(
            status: AuthStatus.success,
            email: email,
            clearFailure: true,
          ),
        );
        return email;
      },
    );
  }

  @override
  Future<void> close() {
    emailController.dispose();
    return super.close();
  }
}
