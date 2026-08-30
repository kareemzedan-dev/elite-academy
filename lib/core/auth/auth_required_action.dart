import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/auth/auth_prompt_reason.dart';
import 'package:elite_academy/core/auth/auth_prompt_sheet.dart';
import 'package:elite_academy/core/auth/session_access.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/session_cubit.dart';

typedef AuthAction = FutureOr<void> Function();

/// Central gate for student-only features.
///
/// Prefer this over scattering `if (isGuest)` in widgets.
class AuthRequiredAction {
  AuthRequiredAction._();

  static bool canUseStudentApis(BuildContext context) {
    return context.read<SessionCubit>().state.canUseStudentApis;
  }

  /// Returns `true` when the user already has a student session, or after
  /// they successfully sign in / register from the prompt.
  static Future<bool> ensure(
    BuildContext context, {
    AuthPromptReason reason = AuthPromptReason.generic,
  }) async {
    if (canUseStudentApis(context)) return true;

    final signedIn = await AuthPromptSheet.show(context, reason: reason);
    if (!signedIn || !context.mounted) return false;
    return canUseStudentApis(context);
  }

  /// Runs [onAuthenticated] only after a real student session is available.
  static Future<void> run(
    BuildContext context, {
    required AuthAction onAuthenticated,
    AuthPromptReason reason = AuthPromptReason.generic,
  }) async {
    final ok = await ensure(context, reason: reason);
    if (!ok || !context.mounted) return;
    await onAuthenticated();
  }
}

/// Push a route only after authentication succeeds.
class AuthRequiredNavigator {
  AuthRequiredNavigator._();

  static Future<T?> push<T extends Object?>(
    BuildContext context, {
    required WidgetBuilder builder,
    AuthPromptReason reason = AuthPromptReason.generic,
  }) async {
    final ok = await AuthRequiredAction.ensure(context, reason: reason);
    if (!ok || !context.mounted) return null;
    return Navigator.of(context).push<T>(
      MaterialPageRoute<T>(builder: builder),
    );
  }
}
