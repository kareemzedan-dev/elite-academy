import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/features/authentication/domain/usecases/reset_password_usecase.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/auth_form_states.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/login_state.dart';

class NewPasswordCubit extends Cubit<NewPasswordState> {
  NewPasswordCubit({
    required this.resetToken,
    required ResetPasswordUseCase resetPasswordUseCase,
  })  : _resetPasswordUseCase = resetPasswordUseCase,
        super(const NewPasswordState());

  final String resetToken;
  final ResetPasswordUseCase _resetPasswordUseCase;

  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  Future<bool> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return false;
    if (resetToken.trim().isEmpty) {
      emit(
        state.copyWith(
          status: AuthStatus.error,
          failure: const ServerFailure(message: 'error_token_expired'),
        ),
      );
      return false;
    }
    emit(state.copyWith(status: AuthStatus.loading, clearFailure: true));

    final result = await _resetPasswordUseCase(
      resetToken: resetToken,
      newPassword: passwordController.text,
    );

    return result.fold(
      onFailure: (failure) {
        emit(state.copyWith(status: AuthStatus.error, failure: failure));
        return false;
      },
      onSuccess: (_) {
        emit(state.copyWith(status: AuthStatus.success, clearFailure: true));
        return true;
      },
    );
  }

  @override
  Future<void> close() {
    passwordController.dispose();
    confirmPasswordController.dispose();
    return super.close();
  }
}
