import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/network/token_storage.dart';
import 'package:elite_academy/features/authentication/domain/validators/auth_validators.dart';
import 'package:elite_academy/features/profile/domain/usecases/delete_account_usecase.dart';

class DeleteAccountState extends Equatable {
  const DeleteAccountState({
    this.isSubmitting = false,
    this.obscurePassword = true,
    this.failure,
  });

  final bool isSubmitting;
  final bool obscurePassword;
  final Failure? failure;

  DeleteAccountState copyWith({
    bool? isSubmitting,
    bool? obscurePassword,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return DeleteAccountState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [isSubmitting, obscurePassword, failure];
}

class DeleteAccountCubit extends Cubit<DeleteAccountState> {
  DeleteAccountCubit({
    required DeleteAccountUseCase deleteAccountUseCase,
    required TokenStorage tokenStorage,
  })  : _deleteAccountUseCase = deleteAccountUseCase,
        _tokenStorage = tokenStorage,
        super(const DeleteAccountState());

  final DeleteAccountUseCase _deleteAccountUseCase;
  final TokenStorage _tokenStorage;
  final passwordController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  String? validatePassword(String? value) => AuthValidators.password(value);

  void toggleObscure() {
    emit(state.copyWith(obscurePassword: !state.obscurePassword));
  }

  Future<bool> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return false;

    emit(state.copyWith(isSubmitting: true, clearFailure: true));

    final result = await _deleteAccountUseCase(
      password: passwordController.text,
    );

    return result.fold(
      onFailure: (failure) {
        emit(state.copyWith(isSubmitting: false, failure: failure));
        return false;
      },
      onSuccess: (_) async {
        await _tokenStorage.clear();
        emit(state.copyWith(isSubmitting: false));
        return true;
      },
    );
  }

  @override
  Future<void> close() {
    passwordController.dispose();
    return super.close();
  }
}
