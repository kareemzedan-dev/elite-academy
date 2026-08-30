import 'package:equatable/equatable.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/features/authentication/domain/entities/user_entity.dart';

enum AuthStatus { initial, loading, success, error }

class LoginState extends Equatable {
  const LoginState({
    this.status = AuthStatus.initial,
    this.rememberMe = false,
    this.failure,
    this.user,
  });

  final AuthStatus status;
  final bool rememberMe;
  final Failure? failure;
  final UserEntity? user;

  bool get isLoading => status == AuthStatus.loading;
  bool get isSuccess => status == AuthStatus.success;
  String? get errorMessage => failure?.message;
  Map<String, String> get fieldErrors =>
      failure is ValidationFailure
          ? (failure! as ValidationFailure).fieldErrors
          : const {};

  LoginState copyWith({
    AuthStatus? status,
    bool? rememberMe,
    Failure? failure,
    UserEntity? user,
    bool clearFailure = false,
  }) {
    return LoginState(
      status: status ?? this.status,
      rememberMe: rememberMe ?? this.rememberMe,
      failure: clearFailure ? null : (failure ?? this.failure),
      user: user ?? this.user,
    );
  }

  @override
  List<Object?> get props => [status, rememberMe, failure, user];
}
