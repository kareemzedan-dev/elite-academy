import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/utils/pull_to_refresh.dart';
import 'package:elite_academy/features/certificate/domain/entities/certificate_item.dart';
import 'package:elite_academy/features/certificate/domain/usecases/get_certificates_usecase.dart';

sealed class CertificatesState extends Equatable {
  const CertificatesState();
}

final class CertificatesLoading extends CertificatesState {
  const CertificatesLoading();

  @override
  List<Object?> get props => [];
}

final class CertificatesLoaded extends CertificatesState {
  const CertificatesLoaded({this.items = const []});

  final List<CertificateItem> items;

  @override
  List<Object?> get props => [items];
}

final class CertificatesError extends CertificatesState {
  const CertificatesError({required this.failure});

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

class CertificatesCubit extends Cubit<CertificatesState> {
  CertificatesCubit({required GetCertificatesUseCase getCertificatesUseCase})
    : _getCertificatesUseCase = getCertificatesUseCase,
      super(const CertificatesLoading());

  final GetCertificatesUseCase _getCertificatesUseCase;
  bool _refreshing = false;

  Future<void> load() async {
    emit(const CertificatesLoading());
    await _fetchCertificates(silent: false);
  }

  Future<void> refresh() {
    return runPullToRefresh(
      screen: 'Certificates',
      isBusy: () => _refreshing,
      setBusy: (busy) => _refreshing = busy,
      action: () => _fetchCertificates(silent: true),
    );
  }

  Future<bool> _fetchCertificates({required bool silent}) async {
    final result = await _getCertificatesUseCase();
    return result.fold(
      onFailure: (failure) {
        if (silent) {
          debugPrint('[PullToRefresh][Certificates] failed: $failure');
          return false;
        }
        emit(CertificatesError(failure: failure));
        return false;
      },
      onSuccess: (certificates) {
        emit(
          CertificatesLoaded(
            items: certificates.map(CertificateItem.fromEntity).toList(),
          ),
        );
        return true;
      },
    );
  }
}
