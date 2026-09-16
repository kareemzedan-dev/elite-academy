import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/user_avatar.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_conversation.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_thread_target.dart';

class ChatConversationTile extends StatelessWidget {
  const ChatConversationTile({
    super.key,
    required this.conversation,
    required this.onTap,
  });

  final ChatConversation conversation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final unread = conversation.studentUnreadCount;
    final title = _title(context);
    final subtitle = _subtitle(context);

    return Material(
      color: isDark ? colors.surface : const Color(0xFFF7F7F7),
      borderRadius: BorderRadius.circular(AppSizes.r16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        child: Padding(
          padding: EdgeInsets.all(AppSizes.p12),
          child: Row(
            children: [
              _avatar(context, title),
              SizedBox(width: AppSizes.p12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSizes.p8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: ColorsManager.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(AppSizes.rFull),
                          ),
                          child: Text(
                            _typeLabel(context),
                            style: StylesManager.subtitleRegular(
                              ColorsManager.primary,
                            ).copyWith(
                              fontSize: AppSizes.sp10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Spacer(),
                        if (_timeLabel.isNotEmpty)
                          Text(
                            _timeLabel,
                            style: StylesManager.subtitleRegular(colors.subtitle)
                                .copyWith(fontSize: AppSizes.sp11),
                          ),
                      ],
                    ),
                    SizedBox(height: AppSizes.h6),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: StylesManager.languageLabel(colors.onSurface)
                          .copyWith(
                        fontSize: AppSizes.sp14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitle.isNotEmpty) ...[
                      SizedBox(height: AppSizes.h4),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: StylesManager.subtitleRegular(colors.subtitle)
                            .copyWith(fontSize: AppSizes.sp12),
                      ),
                    ],
                    SizedBox(height: AppSizes.h4),
                    Text(
                      (conversation.preview ?? '').trim().isEmpty
                          ? context.tr('chat_inbox_no_preview')
                          : conversation.preview!.trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: StylesManager.subtitleRegular(colors.subtitle)
                          .copyWith(fontSize: AppSizes.sp12),
                    ),
                  ],
                ),
              ),
              if (unread > 0) ...[
                SizedBox(width: AppSizes.p8),
                Container(
                  constraints: BoxConstraints(minWidth: AppSizes.w(22)),
                  height: AppSizes.w(22),
                  padding: EdgeInsets.symmetric(horizontal: AppSizes.p6),
                  decoration: const BoxDecoration(
                    color: ColorsManager.primary,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    unread > 99 ? '99+' : '$unread',
                    style: StylesManager.subtitleRegular(ColorsManager.white)
                        .copyWith(
                      fontSize: AppSizes.sp10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _avatar(BuildContext context, String title) {
    if (conversation.type == ChatConversationType.instructor) {
      return UserAvatar(
        name: title,
        imageUrl: conversation.instructorAvatarUrl,
        size: AppSizes.w(44),
      );
    }
    return Container(
      width: AppSizes.w(44),
      height: AppSizes.w(44),
      decoration: BoxDecoration(
        color: ColorsManager.primary.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: AppAssetIcon(
        AssetsManager.chatIcon,
        size: AppSizes.sp20,
        color: ColorsManager.primary,
      ),
    );
  }

  String _title(BuildContext context) {
    switch (conversation.type) {
      case ChatConversationType.support:
        return context.tr('chat_title');
      case ChatConversationType.instructor:
        final name = conversation.displayTitle;
        return name.isEmpty ? context.tr('chat_instructor_fallback') : name;
      case ChatConversationType.service:
        final name = conversation.displayTitle;
        return name.isEmpty ? context.tr('chat_service_fallback') : name;
    }
  }

  String _subtitle(BuildContext context) {
    switch (conversation.type) {
      case ChatConversationType.support:
        return context.tr('chat_inbox_support_subtitle');
      case ChatConversationType.instructor:
        return conversation.displaySubtitle;
      case ChatConversationType.service:
        return context.tr('chat_inbox_service_subtitle');
    }
  }

  String _typeLabel(BuildContext context) {
    return switch (conversation.type) {
      ChatConversationType.support => context.tr('chat_inbox_tab_support'),
      ChatConversationType.service => context.tr('chat_inbox_tab_services'),
      ChatConversationType.instructor =>
        context.tr('chat_inbox_tab_instructors'),
    };
  }

  String get _timeLabel {
    final dt = (conversation.lastMessageAt ?? conversation.updatedAt)
        ?.toLocal();
    if (dt == null) return '';
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }
}
