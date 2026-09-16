import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/network/token_storage.dart';
import 'package:elite_academy/features/authentication/domain/entities/auth_session_entity.dart';
import 'package:elite_academy/features/authentication/domain/entities/user_entity.dart';
import 'package:elite_academy/features/authentication/domain/usecases/get_current_user_usecase.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/session_state.dart';

/// App-wide authenticated session (current user from login / OTP / `/auth/me`).
///
/// [TokenStorage] is the source of truth for the JWT. This cubit hydrates
/// in-memory status + user from that token on cold start and immediately
/// after login — never waiting for the next process launch.
class SessionCubit extends Cubit<SessionState> {
  SessionCubit({
    required GetCurrentUserUseCase getCurrentUserUseCase,
    required TokenStorage tokenStorage,
  })  : _getCurrentUserUseCase = getCurrentUserUseCase,
        _tokenStorage = tokenStorage,
        super(const SessionState());

  final GetCurrentUserUseCase _getCurrentUserUseCase;
  final TokenStorage _tokenStorage;

  /// Loads the current user when a token exists (app start / after auth).
  Future<void> restore() async {
    await _tokenStorage.load();
    await _hydrateFromStoredToken();
  }

  /// Applies login / OTP after the repository has already persisted the JWT.
  ///
  /// Updates in-memory state immediately. If the payload has no user, hydrates
  /// via `/auth/me` using the same path as [restore] — without reverting to
  /// unauthenticated while a student token is still stored.
  Future<void> applyAuthenticatedSession(AuthSessionEntity session) async {
    await _activateStudentSession(session.user);
  }

  Future<void> applyAuthenticatedUser(UserEntity? user) async {
    await _activateStudentSession(user);
  }

  Future<void> _activateStudentSession(UserEntity? user) async {
    if (!_tokenStorage.hasToken) {
      emit(
        const SessionState(
          status: SessionStatus.unauthenticated,
          isGuest: false,
        ),
      );
      return;
    }

    if (_tokenStorage.isGuest) {
      emit(
        const SessionState(
          status: SessionStatus.guest,
          isGuest: true,
        ),
      );
      return;
    }

    if (user != null) {
      unawaited(_tokenStorage.saveRole(user.role));
      emit(
        SessionState(
          status: SessionStatus.authenticated,
          user: user,
          isGuest: false,
        ),
      );
      return;
    }

    await refresh();
  }

  Future<void> _hydrateFromStoredToken() async {
    if (!_tokenStorage.hasToken) {
      emit(
        const SessionState(
          status: SessionStatus.unauthenticated,
          isGuest: false,
        ),
      );
      return;
    }

    if (_tokenStorage.isGuest) {
      emit(
        const SessionState(
          status: SessionStatus.guest,
          isGuest: true,
        ),
      );
      return;
    }

    await refresh();
  }

  /// Fetches `GET /api/auth/me` and stores the user.
  Future<void> refresh() async {
    final keepStudentSession =
        _tokenStorage.hasToken && !_tokenStorage.isGuest;
    final previousUser = state.user;

    if (state.status != SessionStatus.authenticated) {
      emit(
        state.copyWith(
          status: SessionStatus.loading,
          isGuest: false,
        ),
      );
    }

    final result = await _getCurrentUserUseCase();
    final failure = result.failureOrNull;
    if (failure != null) {
      final invalidSession =
          failure is UnauthorizedFailure || failure.statusCode == 401;
      if (invalidSession && !_tokenStorage.isGuest) {
        await _tokenStorage.clear();
      }

      if (_tokenStorage.hasToken && _tokenStorage.isGuest) {
        emit(
          const SessionState(
            status: SessionStatus.guest,
            isGuest: true,
          ),
        );
        return;
      }

      // Student JWT is still valid locally (network blip, non-401 /me).
      // Do not look logged-out; cold start would retry the same token.
      if (keepStudentSession && _tokenStorage.hasToken && !invalidSession) {
        emit(
          SessionState(
            status: SessionStatus.authenticated,
            user: previousUser ?? result.dataOrNull,
            isGuest: false,
          ),
        );
        return;
      }

      emit(
        SessionState(
          status: SessionStatus.unauthenticated,
          isGuest: false,
        ),
      );
      return;
    }

    final user = result.dataOrNull;
    if (user != null) {
      unawaited(_tokenStorage.saveRole(user.role));
    }
    emit(
      SessionState(
        status: SessionStatus.authenticated,
        user: user,
        isGuest: false,
      ),
    );
  }

  void setUser(UserEntity user) {
    unawaited(_tokenStorage.saveRole(user.role));
    emit(
      SessionState(
        status: SessionStatus.authenticated,
        user: user,
        isGuest: false,
      ),
    );
  }

  void setGuest() {
    emit(
      const SessionState(
        status: SessionStatus.guest,
        isGuest: true,
      ),
    );
  }

  void clear() {
    emit(
      const SessionState(
        status: SessionStatus.unauthenticated,
        isGuest: false,
      ),
    );
  }
}
