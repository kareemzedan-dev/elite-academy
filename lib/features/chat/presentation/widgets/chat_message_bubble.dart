import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_message.dart';

class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({super.key, required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isUser = message.isFromUser;

    final bubble = Container(
      constraints: BoxConstraints(maxWidth: AppSizes.screenWidth * 0.72),
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.p14,
        vertical: AppSizes.p12,
      ),
      decoration: BoxDecoration(
        color: isUser
            ? ColorsManager.primary
            : (context.isDarkMode
                ? colors.surface
                : const Color(0xFFF2F2F2)),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppSizes.r16),
          topRight: Radius.circular(AppSizes.r16),
          // Tail toward the outer edge (user = right, support = left).
          bottomLeft: Radius.circular(isUser ? AppSizes.r16 : AppSizes.r(4)),
          bottomRight: Radius.circular(isUser ? AppSizes.r(4) : AppSizes.r16),
        ),
      ),
      child: Text(
        message.text,
        textAlign: TextAlign.start,
        style: StylesManager.subtitleRegular(
          isUser ? ColorsManager.white : colors.onSurface,
        ).copyWith(fontSize: AppSizes.sp14, height: 1.35),
      ),
    );

    final time = Text(
      message.timeLabel,
      style: StylesManager.subtitleRegular(colors.subtitle).copyWith(
        fontSize: AppSizes.sp11,
      ),
    );

    // Physical sides match the reference in both LTR and RTL:
    // user = right (navy), support = left (grey + avatar).
    if (isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Padding(
          padding: EdgeInsets.only(bottom: AppSizes.h12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              bubble,
              SizedBox(height: AppSizes.h4),
              time,
            ],
          ),
        ),
      );
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(bottom: AppSizes.h12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          // Keep avatar on the physical left of the bubble in RTL.
          textDirection: ui.TextDirection.ltr,
          children: [
            CircleAvatar(
              radius: AppSizes.w(12),
              backgroundColor: ColorsManager.primary.withValues(alpha: 0.12),
              backgroundImage: const AssetImage(AssetsManager.appLogo),
            ),
            SizedBox(width: AppSizes.p8),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                bubble,
                SizedBox(height: AppSizes.h4),
                time,
              ],
            ),
          ],
        ),
      ),
    );
  }
}
