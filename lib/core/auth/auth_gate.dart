import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/auth/auth_prompt_reason.dart';
import 'package:elite_academy/core/auth/auth_required_action.dart';
import 'package:elite_academy/core/auth/session_access.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/session_cubit.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/session_state.dart';

/// Blocks building a student-only screen until authentication succeeds.
class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    required this.builder,
    this.reason = AuthPromptReason.generic,
  });

  final WidgetBuilder builder;
  final AuthPromptReason reason;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _checking = true;
  bool _allowed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  Future<void> _check() async {
    if (!mounted) return;
    if (context.read<SessionCubit>().state.canUseStudentApis) {
      setState(() {
        _checking = false;
        _allowed = true;
      });
      return;
    }

    final ok = await AuthRequiredAction.ensure(
      context,
      reason: widget.reason,
    );
    if (!mounted) return;
    if (!ok) {
      Navigator.of(context).maybePop();
      return;
    }
    setState(() {
      _checking = false;
      _allowed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (!_allowed) {
      return const SizedBox.shrink();
    }
    return BlocListener<SessionCubit, SessionState>(
      listenWhen: (prev, next) =>
          prev.canUseStudentApis && !next.canUseStudentApis,
      listener: (context, state) {
        Navigator.of(context).maybePop();
      },
      child: widget.builder(context),
    );
  }
}

Route<T> authGuardedRoute<T extends Object?>({
  required WidgetBuilder builder,
  AuthPromptReason reason = AuthPromptReason.generic,
  RouteSettings? settings,
}) {
  return MaterialPageRoute<T>(
    settings: settings,
    builder: (context) => AuthGate(
      reason: reason,
      builder: builder,
    ),
  );
}
