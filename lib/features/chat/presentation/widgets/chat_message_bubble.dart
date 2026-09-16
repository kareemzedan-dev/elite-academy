import 'dart:io';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/utils/remote_file_actions.dart';
import 'package:elite_academy/core/widgets/app_remote_image.dart';
import 'package:elite_academy/core/widgets/video_poster_image.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_attachment.dart';
import 'package:elite_academy/features/lesson_player/domain/lesson_playback_resolver.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_message.dart';
import 'package:elite_academy/features/chat/presentation/cubits/chat_cubit.dart';

class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({
    super.key,
    required this.message,
    required this.cubit,
  });

  final ChatMessage message;
  final ChatCubit cubit;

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
          bottomLeft: Radius.circular(isUser ? AppSizes.r16 : AppSizes.r(4)),
          bottomRight: Radius.circular(isUser ? AppSizes.r(4) : AppSizes.r16),
        ),
      ),
      child: _buildBody(context, isUser),
    );

    final meta = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          message.timeLabel,
          style: StylesManager.subtitleRegular(colors.subtitle).copyWith(
            fontSize: AppSizes.sp11,
          ),
        ),
        if (isUser) ...[
          SizedBox(width: AppSizes.p4),
          _StatusIcon(status: message.deliveryStatus),
        ],
      ],
    );

    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        bubble,
        SizedBox(height: AppSizes.h4),
        meta,
        if (message.deliveryStatus == ChatDeliveryStatus.failed)
          TextButton(
            onPressed: () => cubit.retryMessage(message),
            child: Text('chat_retry'.tr()),
          ),
      ],
    );

    if (isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Padding(
          padding: EdgeInsets.only(bottom: AppSizes.h12),
          child: column,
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
          textDirection: ui.TextDirection.ltr,
          children: [
            CircleAvatar(
              radius: AppSizes.w(12),
              backgroundColor: ColorsManager.primary.withValues(alpha: 0.12),
              backgroundImage: const AssetImage(AssetsManager.appLogo),
            ),
            SizedBox(width: AppSizes.p8),
            column,
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, bool isUser) {
    final fg = isUser ? ColorsManager.white : context.appColors.onSurface;
    final children = <Widget>[];

    final attachment = message.attachment;
    if (attachment != null) {
      children.add(_buildAttachment(context, attachment, isUser));
    }

    if (message.hasText) {
      if (children.isNotEmpty) {
        children.add(SizedBox(height: AppSizes.h8));
      }
      children.add(
        Text(
          message.text!,
          textAlign: TextAlign.start,
          style: StylesManager.subtitleRegular(fg).copyWith(
            fontSize: AppSizes.sp14,
            height: 1.35,
          ),
        ),
      );
    }

    if (message.deliveryStatus == ChatDeliveryStatus.sending &&
        message.uploadProgress != null) {
      children.add(SizedBox(height: AppSizes.h8));
      children.add(
        LinearProgressIndicator(
          value: message.uploadProgress!.clamp(0, 1),
          backgroundColor: fg.withValues(alpha: 0.2),
          color: fg,
          minHeight: 3,
        ),
      );
    }

    if (children.isEmpty) {
      children.add(
        Text(
          '…',
          style: StylesManager.subtitleRegular(fg),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }

  Widget _buildAttachment(
    BuildContext context,
    ChatAttachment attachment,
    bool isUser,
  ) {
    switch (attachment.kind) {
      case ChatAttachmentKind.image:
        return _ImageAttachment(
          message: message,
          attachment: attachment,
          cubit: cubit,
        );
      case ChatAttachmentKind.video:
        return _VideoAttachment(
          message: message,
          attachment: attachment,
          cubit: cubit,
          isUser: isUser,
        );
      case ChatAttachmentKind.document:
        return _DocumentAttachment(
          attachment: attachment,
          message: message,
          cubit: cubit,
          isUser: isUser,
        );
      case ChatAttachmentKind.audio:
      case ChatAttachmentKind.voice:
        return _AudioAttachment(
          message: message,
          attachment: attachment,
          cubit: cubit,
          isUser: isUser,
        );
    }
  }
}

class _StatusIcon extends StatelessWidget {
  const _StatusIcon({required this.status});

  final ChatDeliveryStatus status;

  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color color = ColorsManager.white.withValues(alpha: 0.85);
    switch (status) {
      case ChatDeliveryStatus.sending:
        icon = Icons.access_time;
      case ChatDeliveryStatus.sent:
        icon = Icons.check;
      case ChatDeliveryStatus.delivered:
        icon = Icons.done_all;
      case ChatDeliveryStatus.seen:
        icon = Icons.done_all;
        color = const Color(0xFF4FC3F7);
      case ChatDeliveryStatus.failed:
        icon = Icons.error_outline;
        color = Colors.redAccent;
    }
    return Icon(icon, size: AppSizes.sp14, color: color);
  }
}

class _ImageAttachment extends StatelessWidget {
  const _ImageAttachment({
    required this.message,
    required this.attachment,
    required this.cubit,
  });

  final ChatMessage message;
  final ChatAttachment attachment;
  final ChatCubit cubit;

  @override
  Widget build(BuildContext context) {
    final local = message.localFilePath;
    final remote = cubit.resolveMediaUrl(attachment.url);
    Widget image;
    if (local != null && File(local).existsSync()) {
      image = Image.file(File(local), fit: BoxFit.cover);
    } else if (remote.isNotEmpty) {
      image = AppRemoteImage(src: remote, fit: BoxFit.cover);
    } else {
      image = const ColoredBox(color: Colors.black12);
    }

    return GestureDetector(
      onTap: remote.isEmpty && local == null
          ? null
          : () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => _FullScreenImage(
                    localPath: local,
                    remoteUrl: remote,
                  ),
                ),
              );
            },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSizes.r12),
        child: SizedBox(
          width: AppSizes.w(200),
          height: AppSizes.h(160),
          child: Stack(
            fit: StackFit.expand,
            children: [
              image,
              if (message.deliveryStatus == ChatDeliveryStatus.sending)
                const ColoredBox(
                  color: Color(0x66000000),
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FullScreenImage extends StatelessWidget {
  const _FullScreenImage({this.localPath, required this.remoteUrl});

  final String? localPath;
  final String remoteUrl;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: InteractiveViewer(
          child: localPath != null && File(localPath!).existsSync()
              ? Image.file(File(localPath!))
              : AppRemoteImage(src: remoteUrl, fit: BoxFit.contain),
        ),
      ),
    );
  }
}

class _VideoAttachment extends StatelessWidget {
  const _VideoAttachment({
    required this.message,
    required this.attachment,
    required this.cubit,
    required this.isUser,
  });

  final ChatMessage message;
  final ChatAttachment attachment;
  final ChatCubit cubit;
  final bool isUser;

  @override
  Widget build(BuildContext context) {
    final fg = isUser ? ColorsManager.white : context.appColors.onSurface;
    final remote = cubit.resolveMediaUrl(attachment.url);
    return InkWell(
      onTap: () {
        final path = message.localFilePath;
        if ((path != null && path.isNotEmpty) || remote.isNotEmpty) {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => _VideoPlayerPage(
                localPath: path,
                remoteUrl: remote,
              ),
            ),
          );
        }
      },
      child: Container(
        width: AppSizes.w(200),
        height: AppSizes.h(140),
        decoration: BoxDecoration(
          color: Colors.black26,
          borderRadius: BorderRadius.circular(AppSizes.r12),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppSizes.r12),
                child: VideoPosterImage(
                  src: resolveVideoThumbnail(videoUrl: remote),
                  titleHint: attachment.fileName,
                ),
              ),
            ),
            Icon(Icons.play_circle_fill, size: AppSizes.sp36, color: fg),
            if (message.deliveryStatus == ChatDeliveryStatus.sending)
              const Positioned.fill(
                child: ColoredBox(
                  color: Color(0x66000000),
                  child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                ),
              ),
            Positioned(
              left: 8,
              bottom: 8,
              child: Text(
                attachment.fileName ?? 'chat_video'.tr(),
                style: StylesManager.subtitleRegular(fg).copyWith(
                  fontSize: AppSizes.sp11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VideoPlayerPage extends StatefulWidget {
  const _VideoPlayerPage({this.localPath, required this.remoteUrl});

  final String? localPath;
  final String remoteUrl;

  @override
  State<_VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<_VideoPlayerPage> {
  late final VideoPlayerController _controller;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    final local = widget.localPath;
    if (local != null && File(local).existsSync()) {
      _controller = VideoPlayerController.file(File(local));
    } else {
      _controller = VideoPlayerController.networkUrl(Uri.parse(widget.remoteUrl));
    }
    _controller.initialize().then((_) {
      if (!mounted) return;
      setState(() => _ready = true);
      _controller.play();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: !_ready
            ? AspectRatio(
                aspectRatio: 16 / 9,
                child: VideoPosterImage(
                  src: resolveVideoThumbnail(videoUrl: widget.remoteUrl),
                  titleHint: 'chat_video'.tr(),
                ),
              )
            : AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    VideoPlayer(_controller),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          if (_controller.value.isPlaying) {
                            _controller.pause();
                          } else {
                            _controller.play();
                          }
                        });
                      },
                      icon: Icon(
                        _controller.value.isPlaying
                            ? Icons.pause_circle
                            : Icons.play_circle,
                        color: Colors.white,
                        size: 56,
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _DocumentAttachment extends StatelessWidget {
  const _DocumentAttachment({
    required this.attachment,
    required this.message,
    required this.cubit,
    required this.isUser,
  });

  final ChatAttachment attachment;
  final ChatMessage message;
  final ChatCubit cubit;
  final bool isUser;

  Future<void> _open(BuildContext context) async {
    await RemoteFileActions.preview(
      context,
      rawUrl: cubit.resolveMediaUrl(attachment.url),
      fileName: attachment.fileName ?? 'chat_document'.tr(),
      localPath: message.localFilePath,
    );
  }

  @override
  Widget build(BuildContext context) {
    final fg = isUser ? ColorsManager.white : context.appColors.onSurface;
    final size = attachment.fileSizeKB;
    return InkWell(
      onTap: () => _open(context),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.insert_drive_file_rounded, color: fg),
          SizedBox(width: AppSizes.p8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attachment.fileName ?? 'chat_document'.tr(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: StylesManager.subtitleRegular(fg).copyWith(
                    fontSize: AppSizes.sp13,
                  ),
                ),
                if (size != null)
                  Text(
                    '$size KB',
                    style: StylesManager.subtitleRegular(
                      fg.withValues(alpha: 0.8),
                    ).copyWith(fontSize: AppSizes.sp11),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AudioAttachment extends StatelessWidget {
  const _AudioAttachment({
    required this.message,
    required this.attachment,
    required this.cubit,
    required this.isUser,
  });

  final ChatMessage message;
  final ChatAttachment attachment;
  final ChatCubit cubit;
  final bool isUser;

  @override
  Widget build(BuildContext context) {
    final fg = isUser ? ColorsManager.white : context.appColors.onSurface;
    final state = cubit.state;
    final isActive = state.playingMessageId == message.id;
    final duration = attachment.durationSeconds != null
        ? Duration(milliseconds: (attachment.durationSeconds! * 1000).round())
        : state.playbackDuration;
    final position = isActive ? state.playbackPosition : Duration.zero;
    final totalMs = duration.inMilliseconds <= 0 ? 1 : duration.inMilliseconds;

    return SizedBox(
      width: AppSizes.w(210),
      child: Row(
        children: [
          IconButton(
            onPressed: () => cubit.toggleAudioPlayback(message),
            icon: Icon(
              isActive && state.playbackPosition < duration
                  ? Icons.pause_circle_filled
                  : Icons.play_circle_filled,
              color: fg,
              size: AppSizes.sp32,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 2,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 6,
                    ),
                    overlayShape: SliderComponentShape.noOverlay,
                  ),
                  child: Slider(
                    value: (position.inMilliseconds / totalMs).clamp(0.0, 1.0),
                    onChanged: isActive
                        ? (v) => cubit.seekAudio(
                              Duration(milliseconds: (v * totalMs).round()),
                            )
                        : null,
                    activeColor: fg,
                    inactiveColor: fg.withValues(alpha: 0.3),
                  ),
                ),
                Text(
                  _format(position) +
                      (attachment.durationSeconds != null
                          ? ' / ${_format(duration)}'
                          : ''),
                  style: StylesManager.subtitleRegular(fg).copyWith(
                    fontSize: AppSizes.sp11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _format(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}
