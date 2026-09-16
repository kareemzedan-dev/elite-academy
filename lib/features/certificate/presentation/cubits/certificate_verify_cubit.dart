import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/features/certificate/domain/entities/certificate_verification_entity.dart';
import 'package:elite_academy/features/certificate/domain/usecases/verify_certificate_usecase.dart';

sealed class CertificateVerifyState extends Equatable {
  const CertificateVerifyState();
}

final class CertificateVerifyInitial extends CertificateVerifyState {
  const CertificateVerifyInitial();

  @override
  List<Object?> get props => [];
}

final class CertificateVerifyLoading extends CertificateVerifyState {
  const CertificateVerifyLoading();

  @override
  List<Object?> get props => [];
}

final class CertificateVerifySuccess extends CertificateVerifyState {
  const CertificateVerifySuccess({required this.result});

  final CertificateVerificationEntity result;

  @override
  List<Object?> get props => [result];
}

final class CertificateVerifyError extends CertificateVerifyState {
  const CertificateVerifyError({required this.failure});

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

class CertificateVerifyCubit extends Cubit<CertificateVerifyState> {
  CertificateVerifyCubit({
    required VerifyCertificateUseCase verifyCertificateUseCase,
  }) : _verifyCertificateUseCase = verifyCertificateUseCase,
       super(const CertificateVerifyInitial());

  final VerifyCertificateUseCase _verifyCertificateUseCase;

  Future<void> verify(String certificateNumber) async {
    final trimmed = certificateNumber.trim();
    if (trimmed.isEmpty) {
      emit(
        const CertificateVerifyError(
          failure: UnknownFailure(
            message: 'certificate_verify_number_required',
          ),
        ),
      );
      return;
    }

    emit(const CertificateVerifyLoading());

    final result = await _verifyCertificateUseCase(trimmed);
    result.fold(
      onFailure: (failure) => emit(CertificateVerifyError(failure: failure)),
      onSuccess: (verification) =>
          emit(CertificateVerifySuccess(result: verification)),
    );
  }

  void reset() {
    emit(const CertificateVerifyInitial());
  }
}
