import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';
import 'package:elite_academy/features/chat/presentation/view_models/chat_view_model.dart';
import 'package:elite_academy/features/chat/presentation/widgets/chat_empty_state.dart';
import 'package:elite_academy/features/chat/presentation/widgets/chat_input_bar.dart';
import 'package:elite_academy/features/chat/presentation/widgets/chat_message_bubble.dart';

class ChatView extends StatelessWidget {
  const ChatView({super.key});

  static const String routeName = '/chat';

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ChatViewModel()..loadDemoConversation(),
      child: const _ChatBody(),
    );
  }
}

class _ChatBody extends StatelessWidget {
  const _ChatBody();

  @override
  Widget build(BuildContext context) {
    AppSizes.init(context);
    final colors = context.appColors;
    final vm = context.watch<ChatViewModel>();

    return Scaffold(
      backgroundColor: colors.scaffoldBackground,
      resizeToAvoidBottomInset: true,
      body: Column(
        children: [
          ColoredBox(
            color: colors.scaffoldBackground,
            child: SafeArea(
              bottom: false,
              child: SizedBox(
                height: AppSizes.h(56),
                width: double.infinity,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSizes.p16),
                  child: Row(
                    children: [
                      _ChatBackButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      SizedBox(width: AppSizes.p12),
                      Expanded(
                        child: Text(
                          'chat_title'.tr(),
                          textAlign: TextAlign.center,
                          style: StylesManager.titleBold(
                            ColorsManager.white,
                          ).copyWith(fontSize: AppSizes.sp16),
                        ),
                      ),
                      SizedBox(width: AppSizes.p12),
                      CircleAvatar(
                        radius: AppSizes.w(18),
                        backgroundColor:
                            ColorsManager.white.withValues(alpha: 0.12),
                        backgroundImage:
                            const AssetImage(AssetsManager.appLogo),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: colors.sheet,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppSizes.r32),
                ),
              ),
              child: Column(
                children: [
                  Expanded(
                    child: vm.isEmpty
                        ? const ChatEmptyState()
                        : ListView.builder(
                            controller: vm.scrollController,
                            padding: EdgeInsetsDirectional.only(
                              start: AppSizes.p16,
                              end: AppSizes.p16,
                              top: AppSizes.h20,
                              bottom: AppSizes.h8,
                            ),
                            itemCount: vm.messages.length,
                            itemBuilder: (context, index) {
                              return ChatMessageBubble(
                                message: vm.messages[index],
                              );
                            },
                          ),
                  ),
                  ChatInputBar(
                    controller: vm.messageController,
                    onSend: vm.sendMessage,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatBackButton extends StatelessWidget {
  const _ChatBackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Material(
      color: isDark
          ? colors.surface
          : colors.buttonBackground.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          width: AppSizes.w40,
          height: AppSizes.w40,
          child: AppBackIcon(
            color: isDark ? colors.onSurface : ColorsManager.white,
            size: AppSizes.sp22,
          ),
        ),
      ),
    );
  }
}
