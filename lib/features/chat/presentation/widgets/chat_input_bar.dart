import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/features/chat/domain/repositories/chat_repository.dart';
import 'package:elite_academy/features/chat/presentation/cubits/chat_cubit.dart';

class ChatInputBar extends StatelessWidget {
  const ChatInputBar({
    super.key,
    required this.cubit,
  });

  final ChatCubit cubit;

  Future<void> _pickAttachment(BuildContext context) async {
    final choice = await showModalBottomSheet<ChatUploadKind>(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.image_outlined),
                title: Text('chat_attach_image'.tr()),
                onTap: () => Navigator.pop(ctx, ChatUploadKind.image),
              ),
              ListTile(
                leading: const Icon(Icons.videocam_outlined),
                title: Text('chat_attach_video'.tr()),
                onTap: () => Navigator.pop(ctx, ChatUploadKind.video),
              ),
              ListTile(
                leading: const Icon(Icons.insert_drive_file_outlined),
                title: Text('chat_attach_document'.tr()),
                onTap: () => Navigator.pop(ctx, ChatUploadKind.document),
              ),
              ListTile(
                leading: const Icon(Icons.audiotrack_outlined),
                title: Text('chat_attach_audio'.tr()),
                onTap: () => Navigator.pop(ctx, ChatUploadKind.audio),
              ),
            ],
          ),
        );
      },
    );
    if (choice == null) return;

    switch (choice) {
      case ChatUploadKind.image:
        final picked = await ImagePicker().pickImage(
          source: ImageSource.gallery,
          imageQuality: 85,
        );
        if (picked == null) return;
        await cubit.sendAttachment(
          kind: ChatUploadKind.image,
          filePath: picked.path,
          fileName: picked.name,
          mimeType: picked.mimeType,
        );
      case ChatUploadKind.video:
        final picked = await ImagePicker().pickVideo(
          source: ImageSource.gallery,
        );
        if (picked == null) return;
        await cubit.sendAttachment(
          kind: ChatUploadKind.video,
          filePath: picked.path,
          fileName: picked.name,
          mimeType: picked.mimeType,
        );
      case ChatUploadKind.document:
        final file = await FilePicker.pickFile(
          type: FileType.custom,
          allowedExtensions: [
            'pdf',
            'doc',
            'docx',
            'xls',
            'xlsx',
            'zip',
            'txt',
          ],
        );
        if (file?.path == null) return;
        await cubit.sendAttachment(
          kind: ChatUploadKind.document,
          filePath: file!.path!,
          fileName: file.name,
        );
      case ChatUploadKind.audio:
        final file = await FilePicker.pickFile(
          type: FileType.custom,
          allowedExtensions: ['mp3', 'm4a', 'aac', 'wav', 'ogg', 'mpeg'],
        );
        if (file?.path == null) return;
        await cubit.sendAttachment(
          kind: ChatUploadKind.audio,
          filePath: file!.path!,
          fileName: file.name,
        );
      case ChatUploadKind.voice:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final actionBg = isDark ? colors.surface : const Color(0xFFF0F0F0);
    final actionIcon = isDark ? colors.onSurface : const Color(0xFF5A5A5A);
    final state = cubit.state;

    if (state.isRecording) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: AppSizes.p16,
            end: AppSizes.p16,
            bottom: AppSizes.h12,
            top: AppSizes.h8,
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: cubit.cancelVoiceRecording,
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              ),
              Expanded(
                child: Text(
                  '${'chat_recording'.tr()}  '
                  '${_format(state.recordingElapsed)}',
                  style: StylesManager.subtitleRegular(Colors.redAccent),
                ),
              ),
              _CircleAction(
                background: ColorsManager.primary,
                onTap: cubit.stopAndSendVoiceRecording,
                child: const Icon(Icons.send, color: Colors.white),
              ),
            ],
          ),
        ),
      );
    }

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: AppSizes.p16,
          end: AppSizes.p16,
          bottom: AppSizes.h12,
          top: AppSizes.h8,
        ),
        child: Directionality(
          textDirection: ui.TextDirection.ltr,
          child: Row(
            children: [
              _CircleAction(
                background: ColorsManager.primary,
                onTap: cubit.sendMessage,
                child: AppAssetIcon(
                  AssetsManager.sendIcon,
                  size: AppSizes.iconAction,
                  color: ColorsManager.white,
                ),
              ),
              SizedBox(width: AppSizes.p8),
              Expanded(
                child: Container(
                  height: AppSizes.h(48),
                  padding: EdgeInsets.symmetric(horizontal: AppSizes.p16),
                  decoration: BoxDecoration(
                    color: isDark ? colors.surface : ColorsManager.white,
                    borderRadius: BorderRadius.circular(AppSizes.rFull),
                    border: Border.all(
                      color: isDark
                          ? colors.tileBorder
                          : ColorsManager.stroke,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Directionality(
                    textDirection: Directionality.of(context),
                    child: TextField(
                      controller: cubit.messageController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => cubit.sendMessage(),
                      style: StylesManager.subtitleRegular(colors.onSurface)
                          .copyWith(fontSize: AppSizes.sp14),
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        hintText: 'chat_input_hint'.tr(),
                        hintStyle:
                            StylesManager.subtitleRegular(colors.subtitle)
                                .copyWith(fontSize: AppSizes.sp14),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: AppSizes.p8),
              _CircleAction(
                background: actionBg,
                onTap: () => _pickAttachment(context),
                child: AppAssetIcon(
                  AssetsManager.attachmentIcon,
                  size: AppSizes.iconAction,
                  color: actionIcon,
                ),
              ),
              SizedBox(width: AppSizes.p8),
              _CircleAction(
                background: actionBg,
                onTap: cubit.startVoiceRecording,
                child: AppAssetIcon(
                  AssetsManager.micIcon,
                  size: AppSizes.iconAction,
                  color: actionIcon,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _format(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}

class _CircleAction extends StatelessWidget {
  const _CircleAction({
    required this.background,
    required this.onTap,
    required this.child,
  });

  final Color background;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: AppSizes.w(44),
          height: AppSizes.w(44),
          child: Center(child: child),
        ),
      ),
    );
  }
}
