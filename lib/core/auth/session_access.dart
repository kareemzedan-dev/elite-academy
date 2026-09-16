import 'package:elite_academy/features/authentication/presentation/cubits/session_state.dart';

extension SessionAccessX on SessionState {
  /// Student JWT session (not guest). User may still be hydrating from `/me`.
  bool get canUseStudentApis =>
      status == SessionStatus.authenticated && !isGuest;

  /// Guest token or no session — must prompt before student features.
  bool get needsAuth => !canUseStudentApis;
}
