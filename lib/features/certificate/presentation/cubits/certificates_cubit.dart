import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/features/certificate/data/models/certificate_model.dart';
import 'package:elite_academy/features/certificate/domain/entities/certificate_entity.dart';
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

  Future<void> load() async {
    emit(const CertificatesLoading());

    final result = await _getCertificatesUseCase();

    result.fold(
      onFailure: (failure) => emit(CertificatesError(failure: failure)),
      onSuccess: (certificates) {
        final items = certificates.map(_mapToItem).toList();
        emit(CertificatesLoaded(items: items));
      },
    );
  }

  CertificateItem _mapToItem(CertificateEntity entity) {
    if (entity is CertificateModel) {
      return entity.toItem();
    }
    final date =
        '${entity.issuedAt.year}-${entity.issuedAt.month.toString().padLeft(2, '0')}-${entity.issuedAt.day.toString().padLeft(2, '0')}';
    return CertificateItem(
      id: entity.id,
      titleKey: entity.courseTitle ?? entity.certificateNumber,
      dateKey: date,
      thumbnailAsset: entity.courseThumbnailUrl?.trim() ?? '',
      certificateAsset: entity.pdfUrl ?? AssetsManager.certificateImage,
      rating: entity.ratingAvg > 0 ? entity.ratingAvg : 5.0,
      maxRating: 5.0,
      lecturesCount: entity.lecturesCount,
      hoursCount: entity.hoursCount,
      pdfUrl: entity.pdfUrl,
      grade: entity.grade,
    );
  }
}
