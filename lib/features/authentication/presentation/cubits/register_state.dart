import 'package:equatable/equatable.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/login_state.dart';

class RegisterState extends Equatable {
  const RegisterState({
    this.status = AuthStatus.initial,
    this.acceptedTerms = false,
    this.termsError,
    this.failure,
    this.registeredEmail,
    this.phoneCountryCode = '+962',
  });

  final AuthStatus status;
  final bool acceptedTerms;
  final String? termsError;
  final Failure? failure;
  final String? registeredEmail;
  final String phoneCountryCode;

  bool get isLoading => status == AuthStatus.loading;
  bool get isSuccess => status == AuthStatus.success;
  Map<String, String> get fieldErrors =>
      failure is ValidationFailure
          ? (failure! as ValidationFailure).fieldErrors
          : const {};

  RegisterState copyWith({
    AuthStatus? status,
    bool? acceptedTerms,
    String? termsError,
    Failure? failure,
    String? registeredEmail,
    String? phoneCountryCode,
    bool clearFailure = false,
    bool clearTermsError = false,
  }) {
    return RegisterState(
      status: status ?? this.status,
      acceptedTerms: acceptedTerms ?? this.acceptedTerms,
      termsError: clearTermsError ? null : (termsError ?? this.termsError),
      failure: clearFailure ? null : (failure ?? this.failure),
      registeredEmail: registeredEmail ?? this.registeredEmail,
      phoneCountryCode: phoneCountryCode ?? this.phoneCountryCode,
    );
  }

  @override
  List<Object?> get props => [
        status,
        acceptedTerms,
        termsError,
        failure,
        registeredEmail,
        phoneCountryCode,
      ];
}
