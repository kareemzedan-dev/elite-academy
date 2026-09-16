import 'package:equatable/equatable.dart';
import 'package:elite_academy/features/authentication/domain/entities/user_entity.dart';

enum SessionStatus { initial, loading, authenticated, guest, unauthenticated }

class SessionState extends Equatable {
  const SessionState({
    this.status = SessionStatus.initial,
    this.user,
    this.isGuest = false,
  });

  final SessionStatus status;
  final UserEntity? user;
  final bool isGuest;

  bool get isAuthenticated =>
      status == SessionStatus.authenticated && !isGuest;

  String get displayName {
    final name = user?.fullName.trim() ?? '';
    if (name.isNotEmpty) return name;
    final email = user?.email.trim() ?? '';
    if (email.isNotEmpty) return email;
    return '';
  }

  String? get avatarUrl => user?.avatarUrl;

  SessionState copyWith({
    SessionStatus? status,
    UserEntity? user,
    bool clearUser = false,
    bool? isGuest,
  }) {
    return SessionState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      isGuest: isGuest ?? this.isGuest,
    );
  }

  @override
  List<Object?> get props => [status, user, isGuest];
}
