import 'package:elite_academy/features/authentication/presentation/cubits/session_state.dart';

extension SessionAccessX on SessionState {
  /// Real student session with a loaded user — required for student APIs.
  bool get canUseStudentApis =>
      status == SessionStatus.authenticated && user != null;

  /// Guest token or no session — must prompt before student features.
  bool get needsAuth => !canUseStudentApis;
}
