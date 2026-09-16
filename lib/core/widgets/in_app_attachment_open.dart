import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:video_player/video_player.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/widgets/app_remote_image.dart';
import 'package:elite_academy/core/widgets/video_poster_image.dart';
import 'package:elite_academy/features/course_details/presentation/views/pdf_viewer_view.dart';
import 'package:elite_academy/features/lesson_player/domain/lesson_playback_resolver.dart';
import 'package:elite_academy/features/lesson_player/presentation/widgets/bunny_stream_embed_player.dart';

enum InAppAttachmentKind { image, video, audio, pdf, document }

class InAppAttachmentOpen {
  InAppAttachmentOpen._();

  static InAppAttachmentKind kindOf({
    required String? fileName,
    required String? url,
  }) {
    final haystack = '${fileName ?? ''} ${url ?? ''}'.toLowerCase();
    final path = (url ?? fileName ?? '').toLowerCase().split('?').first;
    // Cloudinary stores PDFs under `/image/upload/...pdf` — extension wins.
    if (_hasExt(path, const ['.pdf']) || haystack.contains('application/pdf')) {
      return InAppAttachmentKind.pdf;
    }
    if (_hasExt(path, const ['.png', '.jpg', '.jpeg', '.gif', '.webp', '.bmp']) ||
        haystack.contains('image/')) {
      return InAppAttachmentKind.image;
    }
    if (_hasExt(path, const [
          '.mp4',
          '.mov',
          '.m4v',
          '.webm',
          '.mkv',
          '.m3u8',
        ]) ||
        haystack.contains('video/') ||
        isBunnyStreamUrl(url)) {
      return InAppAttachmentKind.video;
    }
    if (_hasExt(path, const ['.mp3', '.m4a', '.aac', '.wav', '.ogg', '.opus']) ||
        haystack.contains('audio/') ||
        haystack.contains('voice')) {
      return InAppAttachmentKind.audio;
    }
    return InAppAttachmentKind.document;
  }

  static bool _hasExt(String path, List<String> exts) =>
      exts.any(path.endsWith);

  static Future<void> open(
    BuildContext context, {
    required String? rawUrl,
    required String fileName,
    String? localPath,
  }) {
    final kind = kindOf(fileName: fileName, url: rawUrl);
    final Widget page;
    switch (kind) {
      case InAppAttachmentKind.image:
        page = InAppImageViewer(
          title: fileName,
          remoteUrl: rawUrl ?? '',
          localPath: localPath,
        );
      case InAppAttachmentKind.video:
        page = InAppVideoViewer(
          title: fileName,
          remoteUrl: rawUrl ?? '',
          localPath: localPath,
        );
      case InAppAttachmentKind.audio:
        page = InAppAudioViewer(
          title: fileName,
          remoteUrl: rawUrl ?? '',
          localPath: localPath,
        );
      case InAppAttachmentKind.pdf:
        page = PdfViewerView(
          fileNameKey: fileName,
          fileUrl: rawUrl,
          localPath: localPath,
        );
      case InAppAttachmentKind.document:
        page = InAppDocumentViewer(
          title: fileName,
          remoteUrl: rawUrl ?? '',
          localPath: localPath,
        );
    }

    return Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => page),
    );
  }
}

class InAppImageViewer extends StatelessWidget {
  const InAppImageViewer({
    super.key,
    required this.title,
    required this.remoteUrl,
    this.localPath,
  });

  final String title;
  final String remoteUrl;
  final String? localPath;

  @override
  Widget build(BuildContext context) {
    final local = localPath;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: Center(
        child: InteractiveViewer(
          child: local != null && File(local).existsSync()
              ? Image.file(File(local), fit: BoxFit.contain)
              : AppRemoteImage(src: remoteUrl, fit: BoxFit.contain),
        ),
      ),
    );
  }
}

class InAppVideoViewer extends StatefulWidget {
  const InAppVideoViewer({
    super.key,
    required this.title,
    required this.remoteUrl,
    this.localPath,
  });

  final String title;
  final String remoteUrl;
  final String? localPath;

  @override
  State<InAppVideoViewer> createState() => _InAppVideoViewerState();
}

class _InAppVideoViewerState extends State<InAppVideoViewer> {
  VideoPlayerController? _controller;
  bool _ready = false;
  bool _failed = false;

  bool get _useBunny {
    final local = widget.localPath;
    if (local != null && File(local).existsSync()) return false;
    return isBunnyStreamUrl(widget.remoteUrl);
  }

  @override
  void initState() {
    super.initState();
    if (_useBunny) return;
    final local = widget.localPath;
    if (local != null && File(local).existsSync()) {
      _controller = VideoPlayerController.file(File(local));
    } else {
      _controller = VideoPlayerController.networkUrl(Uri.parse(widget.remoteUrl));
    }
    _controller!.initialize().then((_) {
      if (!mounted) return;
      setState(() => _ready = true);
      _controller!.play();
    }).catchError((Object error) {
      debugPrint('[VideoDebug] error=$error');
      if (mounted) setState(() => _failed = true);
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_useBunny) {
      final playback = resolveLessonPlayback(videoUrl: widget.remoteUrl);
      final bunny = playback.bunny;
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          title: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        body: bunny == null || !bunny.isPlayable
            ? const Center(child: Icon(Icons.error_outline, color: Colors.white))
            : BunnyStreamEmbedPlayer(
                playback: bunny,
                isPlaying: true,
                progress: 0,
                onReady: () {},
                onPlay: () {},
                onPause: () {},
                onProgress: (_, _, _) {},
                onError: () {
                  if (mounted) setState(() => _failed = true);
                },
              ),
      );
    }

    final controller = _controller;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: Center(
        child: _failed
            ? const Icon(Icons.error_outline, color: Colors.white, size: 48)
            : !_ready || controller == null
                ? AspectRatio(
                    aspectRatio: 16 / 9,
                    child: VideoPosterImage(
                      src: resolveVideoThumbnail(videoUrl: widget.remoteUrl),
                      titleHint: widget.title,
                    ),
                  )
                : AspectRatio(
                    aspectRatio: controller.value.aspectRatio == 0
                        ? 16 / 9
                        : controller.value.aspectRatio,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        VideoPlayer(controller),
                        IconButton(
                          onPressed: () {
                            setState(() {
                              if (controller.value.isPlaying) {
                                controller.pause();
                              } else {
                                controller.play();
                              }
                            });
                          },
                          icon: Icon(
                            controller.value.isPlaying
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

class InAppAudioViewer extends StatefulWidget {
  const InAppAudioViewer({
    super.key,
    required this.title,
    required this.remoteUrl,
    this.localPath,
  });

  final String title;
  final String remoteUrl;
  final String? localPath;

  @override
  State<InAppAudioViewer> createState() => _InAppAudioViewerState();
}

class _InAppAudioViewerState extends State<InAppAudioViewer> {
  final _player = AudioPlayer();
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final local = widget.localPath;
      if (local != null && File(local).existsSync()) {
        await _player.setFilePath(local);
      } else {
        await _player.setUrl(widget.remoteUrl);
      }
      if (!mounted) return;
      setState(() => _ready = true);
      await _player.play();
    } catch (error) {
      debugPrint('[VideoDebug] error=audio $error');
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsManager.primaryDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: Center(
        child: _failed
            ? Text('error_file_unavailable'.tr(), style: const TextStyle(color: Colors.white))
            : !_ready
                ? const CircularProgressIndicator(color: Colors.white)
                : StreamBuilder<PlayerState>(
                    stream: _player.playerStateStream,
                    builder: (context, snapshot) {
                      final playing = snapshot.data?.playing ?? false;
                      return IconButton(
                        iconSize: 72,
                        color: Colors.white,
                        onPressed: () {
                          if (playing) {
                            _player.pause();
                          } else {
                            _player.play();
                          }
                        },
                        icon: Icon(
                          playing ? Icons.pause_circle : Icons.play_circle,
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}

class InAppDocumentViewer extends StatefulWidget {
  const InAppDocumentViewer({
    super.key,
    required this.title,
    required this.remoteUrl,
    this.localPath,
  });

  final String title;
  final String remoteUrl;
  final String? localPath;

  @override
  State<InAppDocumentViewer> createState() => _InAppDocumentViewerState();
}

class _InAppDocumentViewerState extends State<InAppDocumentViewer> {
  WebViewController? _controller;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    final local = widget.localPath;
    Uri? uri;
    if (local != null && File(local).existsSync()) {
      uri = Uri.file(local);
    } else {
      uri = Uri.tryParse(widget.remoteUrl);
    }
    if (uri == null) {
      setState(() {
        _failed = true;
        _loading = false;
      });
      return;
    }

    late final PlatformWebViewControllerCreationParams params;
    if (WebViewPlatform.instance is WebKitWebViewPlatform) {
      params = WebKitWebViewControllerCreationParams(
        allowsInlineMediaPlayback: true,
        mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
      );
    } else {
      params = const PlatformWebViewControllerCreationParams();
    }
    final controller = WebViewController.fromPlatformCreationParams(params);
    await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    final platform = controller.platform;
    if (platform is AndroidWebViewController) {
      await platform.setMediaPlaybackRequiresUserGesture(false);
    }
    await controller.setNavigationDelegate(
      NavigationDelegate(
        onPageFinished: (_) {
          if (mounted) setState(() => _loading = false);
        },
        onWebResourceError: (error) {
          if (error.isForMainFrame == true && mounted) {
            setState(() {
              _failed = true;
              _loading = false;
            });
          }
        },
        onNavigationRequest: (request) {
          final scheme = Uri.tryParse(request.url)?.scheme ?? '';
          if (scheme == 'http' || scheme == 'https' || scheme == 'file' || scheme == 'data') {
            return NavigationDecision.navigate;
          }
          return NavigationDecision.prevent;
        },
      ),
    );
    await controller.loadRequest(uri);
    if (!mounted) return;
    setState(() => _controller = controller);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: Stack(
        children: [
          if (_controller != null) WebViewWidget(controller: _controller!),
          if (_loading) const Center(child: CircularProgressIndicator()),
          if (_failed)
            Center(child: Text('error_file_unavailable'.tr())),
        ],
      ),
    );
  }
}
