import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/utils/app_share.dart';
import 'package:elite_academy/core/utils/pull_to_refresh.dart';
import 'package:elite_academy/features/profile/domain/usecases/get_referral_usecase.dart';

class ReferralState extends Equatable {
  const ReferralState({
    this.code = '',
    this.successfulInvites = 0,
    this.isLoading = false,
    this.failure,
  });

  final String code;
  final int successfulInvites;
  final bool isLoading;
  final Failure? failure;

  ReferralState copyWith({
    String? code,
    int? successfulInvites,
    bool? isLoading,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return ReferralState(
      code: code ?? this.code,
      successfulInvites: successfulInvites ?? this.successfulInvites,
      isLoading: isLoading ?? this.isLoading,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [code, successfulInvites, isLoading, failure];
}

class ReferralCubit extends Cubit<ReferralState> {
  ReferralCubit({required GetReferralUseCase getReferralUseCase})
      : _getReferralUseCase = getReferralUseCase,
        super(const ReferralState(isLoading: true));

  final GetReferralUseCase _getReferralUseCase;
  bool _refreshing = false;

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, clearFailure: true));
    await _fetchReferral(silent: false);
  }

  Future<void> refresh() {
    return runPullToRefresh(
      screen: 'Referral',
      isBusy: () => _refreshing,
      setBusy: (busy) => _refreshing = busy,
      action: () => _fetchReferral(silent: true),
    );
  }

  Future<bool> _fetchReferral({required bool silent}) async {
    final result = await _getReferralUseCase();
    return result.fold(
      onFailure: (failure) {
        if (silent) {
          debugPrint('[PullToRefresh][Referral] failed: $failure');
          return false;
        }
        emit(state.copyWith(isLoading: false, failure: failure));
        return false;
      },
      onSuccess: (referral) {
        emit(
          state.copyWith(
            isLoading: false,
            code: referral.referralCode,
            successfulInvites: referral.successfulInvites,
            clearFailure: true,
          ),
        );
        return true;
      },
    );
  }

  Future<void> copyCode(String code) {
    return Clipboard.setData(ClipboardData(text: code));
  }

  Future<void> shareCode() {
    return AppShare.shareReferralCode(state.code);
  }
}
