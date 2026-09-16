import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/utils/pull_to_refresh.dart';
import 'package:elite_academy/features/services/domain/entities/service_item.dart';
import 'package:elite_academy/features/services/domain/usecases/get_services_usecase.dart';

enum ServicesStatus { initial, loading, loaded, error }

class ServicesState extends Equatable {
  const ServicesState({
    this.status = ServicesStatus.initial,
    this.services = const [],
    this.supportBadge = 0,
    this.notificationBadge = 0,
    this.failure,
  });

  final ServicesStatus status;
  final List<ServiceItem> services;
  final int supportBadge;
  final int notificationBadge;
  final Failure? failure;

  bool get isLoading => status == ServicesStatus.loading;
  bool get hasError => status == ServicesStatus.error;
  bool get isEmpty => status == ServicesStatus.loaded && services.isEmpty;

  ServicesState copyWith({
    ServicesStatus? status,
    List<ServiceItem>? services,
    int? supportBadge,
    int? notificationBadge,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return ServicesState(
      status: status ?? this.status,
      services: services ?? this.services,
      supportBadge: supportBadge ?? this.supportBadge,
      notificationBadge: notificationBadge ?? this.notificationBadge,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props =>
      [status, services, supportBadge, notificationBadge, failure];
}

class ServicesCubit extends Cubit<ServicesState> {
  ServicesCubit({required GetServicesUseCase getServicesUseCase})
      : _getServicesUseCase = getServicesUseCase,
        super(const ServicesState());

  final GetServicesUseCase _getServicesUseCase;
  bool _refreshing = false;

  Future<void> load() async {
    emit(state.copyWith(status: ServicesStatus.loading, clearFailure: true));
    await _fetchServices(silent: false);
  }

  Future<void> refresh() {
    return runPullToRefresh(
      screen: 'Services',
      isBusy: () => _refreshing,
      setBusy: (busy) => _refreshing = busy,
      action: () => _fetchServices(silent: true),
    );
  }

  Future<bool> _fetchServices({required bool silent}) async {
    final result = await _getServicesUseCase();
    return result.fold(
      onFailure: (failure) {
        if (silent) {
          debugPrint('[PullToRefresh][Services] failed: $failure');
          return false;
        }
        emit(state.copyWith(
          status: ServicesStatus.error,
          failure: failure,
        ));
        return false;
      },
      onSuccess: (services) {
        debugPrint(
          '[ServicesDebug] cubit state services count=${services.length}',
        );
        for (final s in services) {
          debugPrint(
            '[ServicesDebug] cubit service id=${s.id} title="${s.titleKey}"',
          );
        }
        emit(state.copyWith(
          status: ServicesStatus.loaded,
          services: services,
          clearFailure: true,
        ));
        return true;
      },
    );
  }
}
