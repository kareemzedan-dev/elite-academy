import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/network/token_storage.dart';
import 'package:elite_academy/features/authentication/domain/usecases/login_usecase.dart';
import 'package:elite_academy/features/authentication/domain/usecases/resend_otp_usecase.dart';
import 'package:elite_academy/features/authentication/domain/usecases/verify_otp_usecase.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/auth_form_states.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/login_state.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/otp_args.dart';

class OtpCubit extends Cubit<OtpState> {
  OtpCubit({
    required String email,
    required OtpFlow flow,
    required VerifyOtpUseCase verifyOtpUseCase,
    required ResendOtpUseCase resendOtpUseCase,
    required LoginUseCase loginUseCase,
    required TokenStorage tokenStorage,
    String? password,
  }) : _verifyOtpUseCase = verifyOtpUseCase,
       _resendOtpUseCase = resendOtpUseCase,
       _loginUseCase = loginUseCase,
       _tokenStorage = tokenStorage,
       _password = password,
       super(OtpState(email: email, flow: flow)) {
    _startTimer();
  }

  final VerifyOtpUseCase _verifyOtpUseCase;
  final ResendOtpUseCase _resendOtpUseCase;
  final LoginUseCase _loginUseCase;
  final TokenStorage _tokenStorage;
  final String? _password;
  Timer? _timer;

  bool get _hasStudentToken => _tokenStorage.hasToken && !_tokenStorage.isGuest;

  void onCodeChanged(String value) {
    emit(state.copyWith(code: value));
  }

  void _startTimer() {
    emit(state.copyWith(secondsRemaining: 60));
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isClosed) {
        timer.cancel();
        return;
      }
      if (state.secondsRemaining <= 0) {
        timer.cancel();
        return;
      }
      emit(state.copyWith(secondsRemaining: state.secondsRemaining - 1));
    });
  }

  Future<void> resend() async {
    if (!state.canResend) return;
    final result = await _resendOtpUseCase(
      email: state.email,
      purpose: state.flow.purpose,
    );
    result.fold(
      onFailure: (failure) {
        emit(state.copyWith(status: AuthStatus.error, failure: failure));
      },
      onSuccess: (_) {
        _startTimer();
        emit(state.copyWith(clearFailure: true));
      },
    );
  }

  Future<bool> submit() async {
    if (state.code.length != 6) return false;
    emit(state.copyWith(status: AuthStatus.loading, clearFailure: true));

    final result = await _verifyOtpUseCase(
      email: state.email,
      code: state.code,
      purpose: state.flow.purpose,
    );

    final failure = result.failureOrNull;
    if (failure != null) {
      emit(state.copyWith(status: AuthStatus.error, failure: failure));
      return false;
    }

    final otpResult = result.dataOrNull!;
    if (state.flow != OtpFlow.register) {
      final resetToken = otpResult.resetToken?.trim() ?? '';
      if (resetToken.isEmpty) {
        emit(
          state.copyWith(
            status: AuthStatus.error,
            failure: const ServerFailure(message: 'error_token_expired'),
          ),
        );
        return false;
      }
      emit(
        state.copyWith(
          status: AuthStatus.success,
          resetToken: resetToken,
          user: otpResult.user,
          clearFailure: true,
        ),
      );
      return true;
    }

    if (_hasStudentToken) {
      emit(
        state.copyWith(
          status: AuthStatus.success,
          user: otpResult.user,
          clearFailure: true,
        ),
      );
      return true;
    }

    final password = _password ?? '';
    if (password.isEmpty) {
      emit(
        state.copyWith(
          status: AuthStatus.error,
          failure: const UnauthorizedFailure(),
        ),
      );
      return false;
    }

    final login = await _loginUseCase(email: state.email, password: password);
    return login.fold(
      onFailure: (loginFailure) {
        emit(state.copyWith(status: AuthStatus.error, failure: loginFailure));
        return false;
      },
      onSuccess: (session) {
        emit(
          state.copyWith(
            status: AuthStatus.success,
            user: session.user ?? otpResult.user,
            clearFailure: true,
          ),
        );
        return true;
      },
    );
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
