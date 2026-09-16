import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/utils/mongo_id.dart';
import 'package:elite_academy/features/certificate/domain/entities/certificate_entity.dart';
import 'package:elite_academy/features/certificate/domain/usecases/get_certificate_by_id_usecase.dart';
import 'package:elite_academy/features/certificate/domain/usecases/get_certificates_usecase.dart';

enum CertificateStatus { loading, loaded, empty, error }

class CertificateState extends Equatable {
  const CertificateState({
    this.status = CertificateStatus.loading,
    this.certificate,
    this.fallbackTitle = '',
    this.failure,
  });

  final CertificateStatus status;
  final CertificateEntity? certificate;
  final String fallbackTitle;
  final Failure? failure;

  String get courseTitle {
    final fromApi = certificate?.courseTitle?.trim() ?? '';
    if (fromApi.isNotEmpty) return fromApi;
    return fallbackTitle.trim();
  }

  @override
  List<Object?> get props => [status, certificate, fallbackTitle, failure];
}

class CertificateCubit extends Cubit<CertificateState> {
  CertificateCubit({
    required GetCertificatesUseCase getCertificatesUseCase,
    required GetCertificateByIdUseCase getCertificateByIdUseCase,
    this.certificateId,
    this.courseId,
    String? courseTitle,
  }) : _getCertificatesUseCase = getCertificatesUseCase,
       _getCertificateByIdUseCase = getCertificateByIdUseCase,
       super(CertificateState(fallbackTitle: courseTitle?.trim() ?? ''));

  final GetCertificatesUseCase _getCertificatesUseCase;
  final GetCertificateByIdUseCase _getCertificateByIdUseCase;
  final String? certificateId;
  final String? courseId;

  Future<void> load() async {
    emit(
      CertificateState(
        status: CertificateStatus.loading,
        fallbackTitle: state.fallbackTitle,
      ),
    );

    final id = certificateId?.trim() ?? '';
    if (id.isNotEmpty) {
      final result = await _getCertificateByIdUseCase(id);
      result.fold(
        onFailure: (failure) {
          if (failure is NotFoundFailure) {
            emit(
              CertificateState(
                status: CertificateStatus.empty,
                fallbackTitle: state.fallbackTitle,
              ),
            );
            return;
          }
          emit(
            CertificateState(
              status: CertificateStatus.error,
              fallbackTitle: state.fallbackTitle,
              failure: failure,
            ),
          );
        },
        onSuccess: (certificate) => emit(
          CertificateState(
            status: CertificateStatus.loaded,
            certificate: certificate,
            fallbackTitle: state.fallbackTitle,
          ),
        ),
      );
      return;
    }

    final result = await _getCertificatesUseCase();
    result.fold(
      onFailure: (failure) => emit(
        CertificateState(
          status: CertificateStatus.error,
          fallbackTitle: state.fallbackTitle,
          failure: failure,
        ),
      ),
      onSuccess: (certificates) {
        final match = _pick(certificates);
        emit(
          CertificateState(
            status: match == null
                ? CertificateStatus.empty
                : CertificateStatus.loaded,
            certificate: match,
            fallbackTitle: state.fallbackTitle,
          ),
        );
      },
    );
  }

  CertificateEntity? _pick(List<CertificateEntity> certificates) {
    final wanted = extractMongoId(courseId);
    if (wanted.isEmpty) return null;
    for (final item in certificates) {
      if (extractMongoId(item.courseId) == wanted) return item;
    }
    return null;
  }
}
