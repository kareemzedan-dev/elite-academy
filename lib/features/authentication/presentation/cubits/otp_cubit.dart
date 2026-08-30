import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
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
  })  : _verifyOtpUseCase = verifyOtpUseCase,
        _resendOtpUseCase = resendOtpUseCase,
        super(OtpState(email: email, flow: flow)) {
    _startTimer();
  }

  final VerifyOtpUseCase _verifyOtpUseCase;
  final ResendOtpUseCase _resendOtpUseCase;
  Timer? _timer;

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
    final result = await _resendOtpUseCase(email: state.email);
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
    );

    return result.fold(
      onFailure: (failure) {
        emit(state.copyWith(status: AuthStatus.error, failure: failure));
        return false;
      },
      onSuccess: (otpResult) {
        emit(
          state.copyWith(
            status: AuthStatus.success,
            resetToken: otpResult.resetToken,
            user: otpResult.user,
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
