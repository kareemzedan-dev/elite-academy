import 'package:equatable/equatable.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/features/authentication/domain/validators/auth_validators.dart';
import 'package:elite_academy/features/profile/domain/usecases/change_password_usecase.dart';

class ChangePasswordState extends Equatable {
  const ChangePasswordState({
    this.isLoading = false,
    this.failure,
  });

  final bool isLoading;
  final Failure? failure;

  ChangePasswordState copyWith({
    bool? isLoading,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return ChangePasswordState(
      isLoading: isLoading ?? this.isLoading,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [isLoading, failure];
}

class ChangePasswordCubit extends Cubit<ChangePasswordState> {
  ChangePasswordCubit({
    required ChangePasswordUseCase changePasswordUseCase,
  })  : _changePasswordUseCase = changePasswordUseCase,
        super(const ChangePasswordState()) {
    currentPasswordController.addListener(_clearFailureOnEdit);
    newPasswordController.addListener(_clearFailureOnEdit);
    confirmPasswordController.addListener(_clearFailureOnEdit);
  }

  final ChangePasswordUseCase _changePasswordUseCase;
  final formKey = GlobalKey<FormState>();
  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  void _clearFailureOnEdit() {
    if (state.failure == null || isClosed) return;
    emit(state.copyWith(clearFailure: true));
  }

  String? validateCurrent(String? value) => AuthValidators.password(value);

  String? validateNew(String? value) {
    final base = AuthValidators.password(value);
    if (base != null) return base;
    if (value == currentPasswordController.text) {
      return 'validation_password_same_as_current'.tr();
    }
    return null;
  }

  String? validateConfirm(String? value) => AuthValidators.confirmPassword(
        value,
        newPasswordController.text,
      );

  Future<bool> submit() async {
    if (state.isLoading) return false;
    if (!(formKey.currentState?.validate() ?? false)) return false;

    emit(state.copyWith(isLoading: true, clearFailure: true));

    final result = await _changePasswordUseCase(
      currentPassword: currentPasswordController.text,
      newPassword: newPasswordController.text,
    );

    return result.fold(
      onFailure: (failure) {
        emit(state.copyWith(isLoading: false, failure: failure));
        return false;
      },
      onSuccess: (_) {
        currentPasswordController.clear();
        newPasswordController.clear();
        confirmPasswordController.clear();
        emit(state.copyWith(isLoading: false, clearFailure: true));
        return true;
      },
    );
  }

  @override
  Future<void> close() {
    currentPasswordController
      ..removeListener(_clearFailureOnEdit)
      ..dispose();
    newPasswordController
      ..removeListener(_clearFailureOnEdit)
      ..dispose();
    confirmPasswordController
      ..removeListener(_clearFailureOnEdit)
      ..dispose();
    return super.close();
  }
}
