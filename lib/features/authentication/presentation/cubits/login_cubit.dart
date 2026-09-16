import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/network/token_storage.dart';
import 'package:elite_academy/features/authentication/domain/usecases/login_usecase.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit({
    required LoginUseCase loginUseCase,
    required TokenStorage tokenStorage,
  })  : _loginUseCase = loginUseCase,
        _tokenStorage = tokenStorage,
        super(const LoginState()) {
    unawaited(_hydrateRememberedEmail());
  }

  final LoginUseCase _loginUseCase;
  final TokenStorage _tokenStorage;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  void toggleRememberMe(bool value) {
    emit(state.copyWith(rememberMe: value));
  }

  Future<void> _hydrateRememberedEmail() async {
    final email = await _tokenStorage.rememberedEmail();
    if (email == null || isClosed) return;
    emailController.text = email;
    emit(state.copyWith(rememberMe: true));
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
        unawaited(_persistRememberMe());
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

  Future<void> _persistRememberMe() async {
    if (state.rememberMe) {
      await _tokenStorage.saveRememberedEmail(emailController.text.trim());
    } else {
      await _tokenStorage.clearRememberedEmail();
    }
  }

  @override
  Future<void> close() {
    emailController.dispose();
    passwordController.dispose();
    return super.close();
  }
}
