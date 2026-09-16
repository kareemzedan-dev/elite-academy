import 'package:flutter/material.dart';
import 'package:elite_academy/core/auth/auth_prompt_reason.dart';
import 'package:elite_academy/core/auth/auth_required_action.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_thread_target.dart';
import 'package:elite_academy/features/chat/presentation/views/chat_inbox_view.dart';
import 'package:elite_academy/features/chat/presentation/views/chat_view.dart';

class ChatNavigator {
  ChatNavigator._();

  static Future<void> openInbox(BuildContext context) {
    return AuthRequiredNavigator.push(
      context,
      reason: AuthPromptReason.chat,
      builder: (_) => const ChatInboxView(),
    );
  }

  static Future<void> openThread(
    BuildContext context, {
    ChatThreadTarget target = const ChatThreadTarget.support(),
  }) {
    return AuthRequiredNavigator.push(
      context,
      reason: AuthPromptReason.chat,
      builder: (_) => ChatView(target: target),
    );
  }

  static Future<void> openSupport(BuildContext context) {
    return openThread(context);
  }
}
