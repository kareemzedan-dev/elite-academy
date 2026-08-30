import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/utils/app_share.dart';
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

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, clearFailure: true));

    final result = await _getReferralUseCase();

    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(isLoading: false, failure: failure),
      ),
      onSuccess: (referral) => emit(
        state.copyWith(
          isLoading: false,
          code: referral.referralCode,
          successfulInvites: referral.successfulInvites,
          clearFailure: true,
        ),
      ),
    );
  }

  Future<void> copyCode(String code) {
    return Clipboard.setData(ClipboardData(text: code));
  }

  Future<void> shareCode() {
    return AppShare.shareReferralCode(state.code);
  }
}
