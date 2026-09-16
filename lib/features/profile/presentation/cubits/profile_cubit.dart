import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/auth/session_access.dart';
import 'package:elite_academy/core/services/locale_service.dart';
import 'package:elite_academy/core/utils/pull_to_refresh.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/session_cubit.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/session_state.dart';
import 'package:elite_academy/features/authentication/domain/entities/user_entity.dart';
import 'package:elite_academy/features/language/domain/entities/app_language.dart';
import 'package:elite_academy/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:elite_academy/features/profile/domain/usecases/update_notification_prefs_usecase.dart';
import 'package:elite_academy/features/profile/presentation/cubits/profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({
    required GetProfileUseCase getProfileUseCase,
    required UpdateNotificationPrefsUseCase updateNotificationPrefsUseCase,
    required SessionCubit sessionCubit,
    AppLanguage? initialLanguage,
  })  : _getProfileUseCase = getProfileUseCase,
        _updateNotificationPrefsUseCase = updateNotificationPrefsUseCase,
        _sessionCubit = sessionCubit,
        super(
          ProfileState(
            language: initialLanguage ?? AppLanguage.arabic,
            user: sessionCubit.state.user,
            status: sessionCubit.state.user != null
                ? ProfileStatus.loaded
                : ProfileStatus.initial,
          ),
        ) {
    _sessionSub = _sessionCubit.stream.listen(_syncFromSession);
  }

  final GetProfileUseCase _getProfileUseCase;
  final UpdateNotificationPrefsUseCase _updateNotificationPrefsUseCase;
  final SessionCubit _sessionCubit;
  late final StreamSubscription<SessionState> _sessionSub;
  bool _refreshing = false;

  void _syncFromSession(SessionState session) {
    final user = session.user;
    if (user == null || isClosed) return;
    if (state.user == user) return;
    emit(state.copyWith(
      status: ProfileStatus.loaded,
      user: user,
      orderNotifications: user.notifyOrderUpdates ?? state.orderNotifications,
      offersNotifications: user.notifyPromotions ?? state.offersNotifications,
      clearFailure: true,
    ));
  }

  Future<void> loadProfile() async {
    if (!_sessionCubit.state.canUseStudentApis) {
      emit(state.copyWith(
        status: ProfileStatus.initial,
        clearFailure: true,
      ));
      return;
    }

    emit(state.copyWith(status: ProfileStatus.loading, clearFailure: true));

    final result = await _getProfileUseCase();

    result.fold(
      onFailure: (failure) {
        emit(state.copyWith(
          status: ProfileStatus.error,
          failure: failure,
        ));
      },
      onSuccess: (user) {
        applyUser(user);
      },
    );
  }

  Future<void> refresh() {
    return runPullToRefresh(
      screen: 'Profile',
      isBusy: () => _refreshing,
      setBusy: (busy) => _refreshing = busy,
      action: () async {
        if (!_sessionCubit.state.canUseStudentApis) return true;
        final result = await _getProfileUseCase();
        return result.fold(
          onFailure: (failure) {
            debugPrint('[PullToRefresh][Profile] failed: $failure');
            return false;
          },
          onSuccess: (user) {
            applyUser(user);
            return true;
          },
        );
      },
    );
  }

  /// Immediately syncs profile + session after an in-app update (no restart).
  void applyUser(UserEntity user) {
    _sessionCubit.setUser(user);
    emit(state.copyWith(
      status: ProfileStatus.loaded,
      user: user,
      orderNotifications: user.notifyOrderUpdates ?? state.orderNotifications,
      offersNotifications: user.notifyPromotions ?? state.offersNotifications,
      clearFailure: true,
    ));
  }

  Future<void> toggleOrderNotifications(bool value) async {
    if (state.orderNotifications == value || state.isTogglingNotifications) {
      return;
    }

    final previousValue = state.orderNotifications;
    emit(state.copyWith(
      orderNotifications: value,
      isTogglingNotifications: true,
    ));

    final result = await _updateNotificationPrefsUseCase(
      notifyOrderUpdates: value,
    );

    if (result.isFailure) {
      emit(state.copyWith(
        orderNotifications: previousValue,
        isTogglingNotifications: false,
      ));
    } else {
      emit(state.copyWith(isTogglingNotifications: false));
    }
  }

  Future<void> toggleOffersNotifications(bool value) async {
    if (state.offersNotifications == value || state.isTogglingNotifications) {
      return;
    }

    final previousValue = state.offersNotifications;
    emit(state.copyWith(
      offersNotifications: value,
      isTogglingNotifications: true,
    ));

    final result = await _updateNotificationPrefsUseCase(
      notifyPromotions: value,
    );

    if (result.isFailure) {
      emit(state.copyWith(
        offersNotifications: previousValue,
        isTogglingNotifications: false,
      ));
    } else {
      emit(state.copyWith(isTogglingNotifications: false));
    }
  }

  Future<void> setLanguage(BuildContext context, AppLanguage language) async {
    if (state.language == language) return;
    emit(state.copyWith(language: language));
    final locale = Locale(language.code);
    await context.setLocale(locale);
    await LocaleService.saveLocale(locale);
  }

  @override
  Future<void> close() {
    _sessionSub.cancel();
    return super.close();
  }
}
