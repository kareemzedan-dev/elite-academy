import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/features/authentication/domain/usecases/login_usecase.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit({required LoginUseCase loginUseCase})
      : _loginUseCase = loginUseCase,
        super(const LoginState());

  final LoginUseCase _loginUseCase;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  void toggleRememberMe(bool value) {
    emit(state.copyWith(rememberMe: value));
  }

  Future<bool> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return false;
    emit(state.copyWith(status: AuthStatus.loading, clearFailure: true));

    final result = await _loginUseCase(
      email: emailController.text.trim(),
      password: passwordController.text,
    );

    return result.fold(
      onFailure: (failure) {
        emit(state.copyWith(status: AuthStatus.error, failure: failure));
        return false;
      },
      onSuccess: (session) {
        emit(
          state.copyWith(
            status: AuthStatus.success,
            user: session.user,
            clearFailure: true,
          ),
        );
        return true;
      },
    );
  }

  @override
  Future<void> close() {
    emailController.dispose();
    passwordController.dispose();
    return super.close();
  }
}
