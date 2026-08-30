import 'package:equatable/equatable.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/features/authentication/domain/entities/user_entity.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/login_state.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/otp_args.dart';

class ForgotPasswordState extends Equatable {
  const ForgotPasswordState({
    this.status = AuthStatus.initial,
    this.failure,
    this.email,
  });

  final AuthStatus status;
  final Failure? failure;
  final String? email;

  bool get isLoading => status == AuthStatus.loading;

  ForgotPasswordState copyWith({
    AuthStatus? status,
    Failure? failure,
    String? email,
    bool clearFailure = false,
  }) {
    return ForgotPasswordState(
      status: status ?? this.status,
      failure: clearFailure ? null : (failure ?? this.failure),
      email: email ?? this.email,
    );
  }

  @override
  List<Object?> get props => [status, failure, email];
}

class OtpState extends Equatable {
  const OtpState({
    required this.email,
    required this.flow,
    this.status = AuthStatus.initial,
    this.code = '',
    this.secondsRemaining = 60,
    this.failure,
    this.resetToken,
    this.user,
  });

  final String email;
  final OtpFlow flow;
  final AuthStatus status;
  final String code;
  final int secondsRemaining;
  final Failure? failure;
  final String? resetToken;
  final UserEntity? user;

  bool get isLoading => status == AuthStatus.loading;
  bool get canResend => secondsRemaining <= 0;
  bool get isSuccess => status == AuthStatus.success;

  OtpState copyWith({
    AuthStatus? status,
    String? code,
    int? secondsRemaining,
    Failure? failure,
    String? resetToken,
    UserEntity? user,
    bool clearFailure = false,
  }) {
    return OtpState(
      email: email,
      flow: flow,
      status: status ?? this.status,
      code: code ?? this.code,
      secondsRemaining: secondsRemaining ?? this.secondsRemaining,
      failure: clearFailure ? null : (failure ?? this.failure),
      resetToken: resetToken ?? this.resetToken,
      user: user ?? this.user,
    );
  }

  @override
  List<Object?> get props => [
        email,
        flow,
        status,
        code,
        secondsRemaining,
        failure,
        resetToken,
        user,
      ];
}

class NewPasswordArgs {
  const NewPasswordArgs({required this.resetToken});
  final String resetToken;
}

class NewPasswordState extends Equatable {
  const NewPasswordState({
    this.status = AuthStatus.initial,
    this.failure,
  });

  final AuthStatus status;
  final Failure? failure;

  bool get isLoading => status == AuthStatus.loading;
  bool get isSuccess => status == AuthStatus.success;

  NewPasswordState copyWith({
    AuthStatus? status,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return NewPasswordState(
      status: status ?? this.status,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [status, failure];
}
