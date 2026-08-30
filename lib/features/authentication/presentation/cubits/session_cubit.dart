import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/network/token_storage.dart';
import 'package:elite_academy/features/authentication/domain/entities/auth_session_entity.dart';
import 'package:elite_academy/features/authentication/domain/entities/user_entity.dart';
import 'package:elite_academy/features/authentication/domain/usecases/get_current_user_usecase.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/session_state.dart';

/// App-wide authenticated session (current user from login / OTP / `/auth/me`).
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
    emit(state.copyWith(status: SessionStatus.loading));

    final result = await _getCurrentUserUseCase();
    result.fold(
      onFailure: (_) {
        emit(
          SessionState(
            status: _tokenStorage.hasToken
                ? (_tokenStorage.isGuest
                    ? SessionStatus.guest
                    : SessionStatus.unauthenticated)
                : SessionStatus.unauthenticated,
            isGuest: _tokenStorage.isGuest,
          ),
        );
      },
      onSuccess: (user) {
        emit(
          SessionState(
            status: SessionStatus.authenticated,
            user: user,
            isGuest: false,
          ),
        );
      },
    );
  }

  /// Applies login / OTP session. Falls back to `/auth/me` when user is missing.
  Future<void> applyAuthenticatedSession(AuthSessionEntity session) async {
    if (session.user != null) {
      emit(
        SessionState(
          status: SessionStatus.authenticated,
          user: session.user,
          isGuest: false,
        ),
      );
      return;
    }
    await refresh();
  }

  Future<void> applyAuthenticatedUser(UserEntity? user) async {
    if (user != null) {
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

  void setUser(UserEntity user) {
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
