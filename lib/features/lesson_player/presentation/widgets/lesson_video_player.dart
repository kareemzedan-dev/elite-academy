import 'dart:async';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:video_player/video_player.dart';
import 'package:elite_academy/core/network/api_constants.dart';
import 'package:elite_academy/core/network/token_storage.dart';
import 'package:elite_academy/core/security/screen_protection_service.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_orientation.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';
import 'package:elite_academy/core/widgets/app_remote_image.dart';
import 'package:elite_academy/core/widgets/video_poster_image.dart';
import 'package:elite_academy/features/lesson_player/domain/entities/lesson_playback_source.dart';
import 'package:elite_academy/features/lesson_player/domain/lesson_playback_resolver.dart';
import 'package:elite_academy/features/lesson_player/presentation/widgets/bunny_stream_embed_player.dart';

class LessonVideoPlayer extends StatefulWidget {
  const LessonVideoPlayer({
    super.key,
    required this.thumbnailAsset,
    required this.isPlaying,
    required this.progress,
    required this.positionLabel,
    required this.durationLabel,
    required this.onBack,
    required this.onTogglePlay,
    required this.onSeek,
    required this.onSkipBack,
    required this.onSkipForward,
    this.onPlaybackProgress,
    this.onPlaybackPlay,
    this.onPlaybackPause,
    this.onFlushProgress,
    this.startSeconds = 0,
    this.playback = const LessonPlaybackSource(),
    this.videoUrl,
    this.titleHint,
  });

  final String thumbnailAsset;
  final LessonPlaybackSource playback;
  final String? videoUrl;
  final String? titleHint;
  final bool isPlaying;
  final double progress;
  final String positionLabel;
  final String durationLabel;

  /// Resume offset from saved lesson progress (seconds).
  final double startSeconds;
  final VoidCallback onBack;
  final VoidCallback onTogglePlay;
  final ValueChanged<double> onSeek;
  final VoidCallback onSkipBack;
  final VoidCallback onSkipForward;

  /// Real player clock updates (Bunny / video_player).
  final void Function({
    required double currentTimeSeconds,
    required double durationSeconds,
    required double progress,
    bool ended,
  })? onPlaybackProgress;
  final VoidCallback? onPlaybackPlay;
  final VoidCallback? onPlaybackPause;
  final Future<void> Function()? onFlushProgress;

  @override
  State<LessonVideoPlayer> createState() => _LessonVideoPlayerState();
}

mixin _SafeRebuild<T extends StatefulWidget> on State<T> {
  bool _rebuildQueued = false;

  void _rebuildAfterFrame() {
    if (!mounted || _rebuildQueued) return;
    _rebuildQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _rebuildQueued = false;
      if (mounted) setState(() {});
    });
  }
}

class _LessonVideoPlayerState extends State<LessonVideoPlayer>
    with WidgetsBindingObserver, _SafeRebuild {
  final GlobalKey<BunnyStreamEmbedPlayerState> _bunnyKey =
      GlobalKey<BunnyStreamEmbedPlayerState>();

  VideoPlayerController? _controller;
  LessonPlaybackSource? _source;
  bool _initialized = false;
  bool _initializing = false;
  bool _initFailed = false;
  bool _hasStartedPlayback = false;
  bool _missingUrl = false;
  bool _seeking = false;
  bool _fullscreenOpen = false;
  bool _showControls = true;
  int _initToken = 0;
  DateTime? _lastBunnyUiAt;
  Duration _bunnyPosition = Duration.zero;
  Duration _bunnyDuration = Duration.zero;
  Timer? _hideControlsTimer;
  int _lastCaptureBlockGeneration = 0;
  bool _didApplyInitialSeek = false;

  static const _controlsHideDelay = Duration(seconds: 3);

  bool get _useBunny => _source?.usesBunnyPlayer == true;

  bool get _useDirectVideo =>
      !_useBunny &&
      _initialized &&
      _controller != null &&
      !_initFailed &&
      !_fullscreenOpen;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _lastCaptureBlockGeneration =
        ScreenProtectionService.instance.captureBlockGeneration;
    ScreenProtectionService.instance.addListener(_onScreenProtectionChanged);
    if (widget.isPlaying) {
      _hasStartedPlayback = true;
    }
    _bootstrapPlayback();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      unawaited(widget.onFlushProgress?.call() ?? Future<void>.value());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    ScreenProtectionService.instance.removeListener(_onScreenProtectionChanged);
    unawaited(widget.onFlushProgress?.call() ?? Future<void>.value());
    _cancelHideControlsTimer();
    _disposeDirectController();
    super.dispose();
  }

  void _onScreenProtectionChanged() {
    final service = ScreenProtectionService.instance;
    final generation = service.captureBlockGeneration;
    if (generation > _lastCaptureBlockGeneration) {
      _lastCaptureBlockGeneration = generation;
      _forcePauseForCapture();
    }
    if (mounted) setState(() {});
  }

  void _forcePauseForCapture() {
    if (!mounted) return;
    if (widget.isPlaying) {
      widget.onTogglePlay();
    }
    unawaited(_bunnyKey.currentState?.pause() ?? Future<void>.value());
    _controller?.pause();
  }

  @override
  void didUpdateWidget(covariant LessonVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldSource = _resolveSource(oldWidget);
    final newSource = _resolveSource(widget);
    if (_sourceKey(oldSource) != _sourceKey(newSource)) {
      _disposeDirectController();
      _hasStartedPlayback = widget.isPlaying;
      _bootstrapPlayback();
      return;
    }

    if (widget.isPlaying) {
      _hasStartedPlayback = true;
    }

    if (oldWidget.isPlaying != widget.isPlaying) {
      _onPlayStateChanged(widget.isPlaying);
    }

    if (_useBunny) return;

    final controller = _controller;
    if (!_initialized || controller == null) return;

    if (widget.isPlaying && !controller.value.isPlaying) {
      controller.play();
    } else if (!widget.isPlaying && controller.value.isPlaying) {
      controller.pause();
    }
  }

  void _onPlayStateChanged(bool isPlaying) {
    if (isPlaying) {
      if (_showControls) {
        _scheduleHideControls();
      }
    } else {
      _cancelHideControlsTimer();
      if (!_showControls && mounted) {
        setState(() => _showControls = true);
      }
    }
  }

  void _cancelHideControlsTimer() {
    _hideControlsTimer?.cancel();
    _hideControlsTimer = null;
  }

  void _scheduleHideControls() {
    _cancelHideControlsTimer();
    if (!widget.isPlaying || _fullscreenOpen) return;
    _hideControlsTimer = Timer(_controlsHideDelay, () {
      if (!mounted || !widget.isPlaying) return;
      setState(() => _showControls = false);
    });
  }

  void _setControlsVisible(bool visible, {bool userInteraction = false}) {
    _cancelHideControlsTimer();
    if (_showControls != visible) {
      setState(() => _showControls = visible);
    } else if (userInteraction) {
      setState(() {});
    }
    if (visible && widget.isPlaying && !_fullscreenOpen) {
      _scheduleHideControls();
    }
  }

  void _onSurfaceTap() {
    if (_initializing || _initFailed) return;
    if (_showControls) {
      if (widget.isPlaying) {
        _setControlsVisible(false);
      }
    } else {
      _setControlsVisible(true, userInteraction: true);
    }
  }

  void _onControlInteraction(VoidCallback action) {
    _setControlsVisible(true, userInteraction: true);
    action();
  }

  LessonPlaybackSource _resolveSource(LessonVideoPlayer w) {
    final playback = w.playback;
    if (playback.bunny != null || playback.directUrl != null) {
      return playback;
    }
    if (w.videoUrl != null && w.videoUrl!.trim().isNotEmpty) {
      return resolveLessonPlayback(videoUrl: w.videoUrl);
    }
    return playback;
  }

  String _sourceKey(LessonPlaybackSource source) {
    if (source.usesBunnyPlayer) {
      final b = source.bunny!;
      return 'bunny:${b.embedUrl}|${b.libraryId}|${b.videoId}|${b.playlistUrl}|${b.token}|${b.expires}';
    }
    return 'direct:${source.directUrl}';
  }

  Future<void> _bootstrapPlayback() async {
    final source = _resolveSource(widget);
    _source = source;

    if (source.usesBunnyPlayer) {
      setState(() {
        _initializing = false;
        _initialized = true;
        _initFailed = false;
        _missingUrl = false;
      });
      return;
    }

    await _initDirectController(source.directUrl);
  }

  Future<void> _initDirectController(String? resolved) async {
    final token = ++_initToken;

    if (resolved == null || resolved.isEmpty) {
      if (!mounted || token != _initToken) return;
      setState(() {
        _initializing = false;
        _initialized = false;
        _initFailed = true;
        _missingUrl = true;
      });
      debugPrint(
        '[LessonVideo] missing/invalid videoUrl raw="${widget.videoUrl}"',
      );
      return;
    }

    setState(() {
      _initializing = true;
      _initialized = false;
      _initFailed = false;
      _missingUrl = false;
    });

    debugPrint('[VideoDebug] rawUrl=$resolved');
    debugPrint('[VideoDebug] provider=direct');
    debugPrint('[VideoDebug] playerType=video_player');
    debugPrint('[VideoDebug] loading');
    debugPrint('[LessonVideo] initializing networkUrl=$resolved');

    final headers = _videoHttpHeaders(resolved);
    final controller = VideoPlayerController.networkUrl(
      Uri.parse(resolved),
      httpHeaders: headers,
    );
    _controller = controller;

    try {
      await controller.initialize();
      if (!mounted || token != _initToken) {
        await controller.dispose();
        return;
      }

      controller.addListener(_onVideoTick);
      final duration = controller.value.duration;
      if (!_didApplyInitialSeek && duration.inMilliseconds > 0) {
        _didApplyInitialSeek = true;
        final resumeMs = widget.startSeconds > 0
            ? (widget.startSeconds * 1000).round()
            : (widget.progress.clamp(0.0, 0.95) * duration.inMilliseconds)
                .round();
        if (resumeMs > 0 && resumeMs < duration.inMilliseconds - 500) {
          await controller.seekTo(Duration(milliseconds: resumeMs));
        }
      }
      if (!mounted || token != _initToken) return;

      setState(() {
        _initialized = true;
        _initializing = false;
        _initFailed = false;
      });

      debugPrint('[VideoDebug] loaded');
      debugPrint('[VideoDebug] play');
      debugPrint(
        '[LessonVideo] ready duration=${duration.inMilliseconds}ms '
        'size=${controller.value.size}',
      );

      if (widget.isPlaying) {
        await controller.play();
      }
    } catch (error, stack) {
      debugPrint('[VideoDebug] error=$error');
      debugPrint('[LessonVideo] initialize failed: $error\n$stack');
      await controller.dispose();
      if (!mounted || token != _initToken) return;
      if (identical(_controller, controller)) {
        _controller = null;
      }
      setState(() {
        _initialized = false;
        _initializing = false;
        _initFailed = true;
        _missingUrl = false;
      });
    }
  }

  Map<String, String> _videoHttpHeaders(String url) {
    final headers = <String, String>{};
    try {
      final token = context.read<TokenStorage>().token;
      final apiHost = Uri.parse(ApiConstants.baseUrl).host.toLowerCase();
      final videoHost = Uri.tryParse(url)?.host.toLowerCase();
      if (token != null &&
          token.isNotEmpty &&
          videoHost != null &&
          videoHost == apiHost) {
        headers['Authorization'] = 'Bearer $token';
      }
    } catch (_) {
      // TokenStorage may be unavailable in isolated tests.
    }
    return headers;
  }

  void _onVideoTick() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || _seeking) {
      return;
    }
    final duration = controller.value.duration;
    if (duration.inMilliseconds <= 0) return;
    final position = controller.value.position;
    final progress = (position.inMilliseconds / duration.inMilliseconds)
        .clamp(0.0, 1.0);

    _rebuildAfterFrame();

    widget.onPlaybackProgress?.call(
      currentTimeSeconds: position.inMilliseconds / 1000.0,
      durationSeconds: duration.inMilliseconds / 1000.0,
      progress: progress,
      ended: progress >= 0.995 ||
          (duration - position).inMilliseconds.abs() < 500,
    );
  }

  void _onBunnyProgress(
    double progress,
    Duration position,
    Duration duration,
  ) {
    _bunnyPosition = position;
    _bunnyDuration = duration;

    final now = DateTime.now();
    final shouldPaintUi = _lastBunnyUiAt == null ||
        now.difference(_lastBunnyUiAt!) >= const Duration(milliseconds: 200);
    if (shouldPaintUi && mounted) {
      _lastBunnyUiAt = now;
      setState(() {});
    }

    widget.onPlaybackProgress?.call(
      currentTimeSeconds: position.inMilliseconds / 1000.0,
      durationSeconds: duration.inMilliseconds / 1000.0,
      progress: progress,
      ended: progress >= 0.995,
    );
  }

  void _disposeDirectController() {
    _initToken++;
    _controller?.removeListener(_onVideoTick);
    _controller?.dispose();
    _controller = null;
    _initialized = false;
    _initializing = false;
    _initFailed = false;
    _missingUrl = false;
  }

  String _formatDuration(Duration value) {
    final totalSeconds = value.inSeconds;
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  Future<void> _handleSeek(double value) async {
    _onControlInteraction(() {});
    widget.onSeek(value);
    if (_useBunny) {
      await _bunnyKey.currentState?.seekToProgress(value);
      return;
    }
    final controller = _controller;
    if (!_initialized || controller == null) return;
    final duration = controller.value.duration;
    if (duration.inMilliseconds <= 0) return;
    _seeking = true;
    await controller.seekTo(
      Duration(
        milliseconds: (value.clamp(0.0, 1.0) * duration.inMilliseconds).round(),
      ),
    );
    _seeking = false;
    if (mounted) setState(() {});
  }

  Future<void> _handleSkip(int seconds) async {
    _onControlInteraction(() {});
    if (seconds < 0) {
      widget.onSkipBack();
    } else {
      widget.onSkipForward();
    }
    if (_useBunny) {
      await _bunnyKey.currentState?.seekBySeconds(seconds);
      return;
    }
    final controller = _controller;
    if (!_initialized || controller == null) return;
    final duration = controller.value.duration;
    final target = controller.value.position + Duration(seconds: seconds);
    final clamped = target < Duration.zero
        ? Duration.zero
        : (target > duration ? duration : target);
    _seeking = true;
    await controller.seekTo(clamped);
    _seeking = false;
    if (duration.inMilliseconds > 0) {
      widget.onSeek(
        (clamped.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0),
      );
    }
    if (mounted) setState(() {});
  }

  Future<void> _handleTogglePlay() async {
    _onControlInteraction(() {});
    // Do not start playback while iOS screen capture / sharing is active.
    if (!widget.isPlaying &&
        ScreenProtectionService.instance.shouldBlockPlayback) {
      return;
    }
    widget.onTogglePlay();
  }

  Future<void> _enterFullscreen() async {
    if (_fullscreenOpen) return;
    _onControlInteraction(() {});
    _cancelHideControlsTimer();

    setState(() => _fullscreenOpen = true);

    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    if (!mounted) return;

    if (_useBunny && _source?.bunny != null) {
      final startSeconds = _bunnyPosition.inMilliseconds / 1000.0;
      final progress = _bunnyDuration.inMilliseconds > 0
          ? (_bunnyPosition.inMilliseconds / _bunnyDuration.inMilliseconds)
              .clamp(0.0, 1.0)
          : widget.progress;

      await Navigator.of(context, rootNavigator: true).push(
        PageRouteBuilder<void>(
          opaque: true,
          barrierDismissible: false,
          pageBuilder: (context, animation, secondaryAnimation) {
            return _BunnyFullscreenPage(
              playback: _source!.bunny!,
              isPlaying: widget.isPlaying,
              progress: progress,
              startSeconds: startSeconds,
              onTogglePlay: widget.onTogglePlay,
              onSeek: (value) {
                widget.onSeek(value);
              },
              onSkipBack: () => widget.onSkipBack(),
              onSkipForward: () => widget.onSkipForward(),
              onProgress: (p, pos, dur) {
                _onBunnyProgress(p, pos, dur);
              },
              onPlaybackPlay: widget.onPlaybackPlay,
              onPlaybackPause: widget.onPlaybackPause,
              onClose: () => Navigator.of(context).pop(),
              formatDuration: _formatDuration,
            );
          },
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    } else {
      final controller = _controller;
      if (!_initialized || controller == null) {
        await _restorePortraitUi();
        if (mounted) setState(() => _fullscreenOpen = false);
        return;
      }

      await Navigator.of(context, rootNavigator: true).push(
        PageRouteBuilder<void>(
          opaque: true,
          barrierDismissible: false,
          pageBuilder: (context, animation, secondaryAnimation) {
            return _LessonVideoFullscreenPage(
              controller: controller,
              isPlaying: widget.isPlaying,
              onTogglePlay: widget.onTogglePlay,
              onSeek: _handleSeek,
              onSkipBack: () => _handleSkip(-15),
              onSkipForward: () => _handleSkip(15),
              onClose: () => Navigator.of(context).pop(),
              formatDuration: _formatDuration,
            );
          },
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );

      if (widget.isPlaying && !controller.value.isPlaying) {
        await controller.play();
      } else if (!widget.isPlaying && controller.value.isPlaying) {
        await controller.pause();
      }
    }

    await _restorePortraitUi();
    if (!mounted) return;
    setState(() => _fullscreenOpen = false);
    if (widget.isPlaying) {
      _setControlsVisible(true);
    }

    // Re-sync inline Bunny player to last known fullscreen position.
    if (_useBunny && _bunnyDuration.inMilliseconds > 0) {
      final p = (_bunnyPosition.inMilliseconds / _bunnyDuration.inMilliseconds)
          .clamp(0.0, 1.0);
      await _bunnyKey.currentState?.seekToProgress(p);
    }
  }

  Future<void> _restorePortraitUi() async {
    await AppOrientation.applyFromPlatformView();
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final useDirect = _useDirectVideo;
    final useBunny = _useBunny;
    final interactive = (useDirect || useBunny) && !_initFailed;

    final aspectRatio = useDirect && controller!.value.aspectRatio > 0
        ? controller.value.aspectRatio
        : 16 / 10;

    final String positionLabel;
    final String durationLabel;
    final double progress;
    if (useBunny) {
      positionLabel = _bunnyDuration.inMilliseconds > 0
          ? _formatDuration(_bunnyPosition)
          : widget.positionLabel;
      durationLabel = _bunnyDuration.inMilliseconds > 0
          ? _formatDuration(_bunnyDuration)
          : widget.durationLabel;
      progress = _bunnyDuration.inMilliseconds > 0
          ? (_bunnyPosition.inMilliseconds / _bunnyDuration.inMilliseconds)
              .clamp(0.0, 1.0)
          : widget.progress;
    } else if (useDirect && controller != null) {
      positionLabel = _formatDuration(controller.value.position);
      durationLabel = _formatDuration(controller.value.duration);
      progress = controller.value.duration.inMilliseconds > 0
          ? (controller.value.position.inMilliseconds /
                  controller.value.duration.inMilliseconds)
              .clamp(0.0, 1.0)
          : 0.0;
    } else {
      positionLabel = '0:00';
      durationLabel = '--:--';
      progress = 0.0;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.r20),
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (useBunny && _source?.bunny != null)
              Offstage(
                offstage: _fullscreenOpen ||
                    ScreenProtectionService.instance.shouldHideSensitiveContent,
                child: TickerMode(
                  enabled: !_fullscreenOpen &&
                      !ScreenProtectionService
                          .instance.shouldHideSensitiveContent,
                  child: IgnorePointer(
                    child: BunnyStreamEmbedPlayer(
                      key: _bunnyKey,
                      playback: _source!.bunny!,
                      isPlaying: widget.isPlaying &&
                          !_fullscreenOpen &&
                          !ScreenProtectionService
                              .instance.shouldBlockPlayback,
                      progress: widget.progress,
                      startSeconds: widget.startSeconds,
                      onReady: () {
                        if (mounted) {
                          setState(() {
                            _initialized = true;
                            _initializing = false;
                            _initFailed = false;
                          });
                          if (widget.isPlaying &&
                              !ScreenProtectionService
                                  .instance.shouldBlockPlayback) {
                            _scheduleHideControls();
                          }
                        }
                      },
                      onPlay: () {
                        if (ScreenProtectionService
                            .instance.shouldBlockPlayback) {
                          unawaited(_bunnyKey.currentState?.pause());
                          return;
                        }
                        if (widget.onPlaybackPlay != null) {
                          widget.onPlaybackPlay!();
                        } else if (!widget.isPlaying) {
                          widget.onTogglePlay();
                        }
                      },
                      onPause: () {
                        if (widget.onPlaybackPause != null) {
                          widget.onPlaybackPause!();
                        } else if (widget.isPlaying) {
                          widget.onTogglePlay();
                        }
                      },
                      onProgress: _onBunnyProgress,
                      onError: () {
                        if (!mounted) return;
                        setState(() {
                          _initFailed = true;
                          _initializing = false;
                          _initialized = false;
                        });
                      },
                    ),
                  ),
                ),
              )
            else if (useDirect)
              IgnorePointer(
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: controller!.value.size.width,
                    height: controller.value.size.height,
                    child: VideoPlayer(controller),
                  ),
                ),
              )
            else if (_fullscreenOpen)
              const ColoredBox(color: ColorsManager.black)
            else
              AppRemoteImage(
                src: widget.thumbnailAsset,
                fit: BoxFit.cover,
                matchTextDirection: false,
                width: double.infinity,
                height: double.infinity,
                titleHint: widget.titleHint,
                fallbackSeed: widget.titleHint,
                placeholder: AssetsManager.videoThum,
              ),
            if (!_hasStartedPlayback && !_initFailed && !_fullscreenOpen)
              Positioned.fill(
                child: IgnorePointer(
                  child: VideoPosterImage(
                    src: widget.thumbnailAsset,
                    titleHint: widget.titleHint,
                  ),
                ),
              ),
            if (_initializing)
              const Center(
                child: CircularProgressIndicator(
                  color: ColorsManager.white,
                  strokeWidth: 2.5,
                ),
              ),
            if (_initFailed && !_initializing)
              _VideoFallbackOverlay(
                missingUrl: _missingUrl,
                onRetry: _missingUrl ? null : _bootstrapPlayback,
              ),
            if (!_initializing && !_initFailed && !_fullscreenOpen)
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _onSurfaceTap,
                  child: const SizedBox.expand(),
                ),
              ),
            if (!_initializing && !_initFailed && !_fullscreenOpen)
              _PlayerControlsOverlay(
                visible: _showControls,
                isPlaying: widget.isPlaying,
                interactive: interactive,
                positionLabel: positionLabel,
                durationLabel: durationLabel,
                progress: progress,
                showBack: true,
                onBack: widget.onBack,
                onTogglePlay: _handleTogglePlay,
                onSeek: _handleSeek,
                onSkipBack: () => _handleSkip(-15),
                onSkipForward: () => _handleSkip(15),
                onFullscreen: _enterFullscreen,
                isFullscreen: false,
                centerIconSize: AppSizes.w(48),
                skipIconSize: AppSizes.w(40),
              ),
          ],
        ),
      ),
    );
  }
}

class _VideoFallbackOverlay extends StatelessWidget {
  const _VideoFallbackOverlay({
    required this.missingUrl,
    this.onRetry,
  });

  final bool missingUrl;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final key = missingUrl
        ? 'lesson_player_video_unavailable'
        : 'lesson_player_video_load_failed';

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSizes.p16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.videocam_off_rounded,
              color: ColorsManager.white.withValues(alpha: 0.9),
              size: AppSizes.sp32,
            ),
            SizedBox(height: AppSizes.h8),
            Text(
              context.tr(key),
              textAlign: TextAlign.center,
              style: StylesManager.subtitleRegular(ColorsManager.white)
                  .copyWith(fontSize: AppSizes.sp12),
            ),
            if (onRetry != null) ...[
              SizedBox(height: AppSizes.h10),
              TextButton(
                onPressed: onRetry,
                style: TextButton.styleFrom(
                  foregroundColor: ColorsManager.white,
                ),
                child: Text(context.tr('lesson_player_video_retry')),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PlayerControlsOverlay extends StatelessWidget {
  const _PlayerControlsOverlay({
    required this.visible,
    required this.isPlaying,
    required this.interactive,
    required this.positionLabel,
    required this.durationLabel,
    required this.progress,
    required this.onTogglePlay,
    required this.onSeek,
    required this.onSkipBack,
    required this.onSkipForward,
    required this.onFullscreen,
    required this.isFullscreen,
    required this.centerIconSize,
    required this.skipIconSize,
    this.showBack = false,
    this.onBack,
  });

  final bool visible;
  final bool isPlaying;
  final bool interactive;
  final String positionLabel;
  final String durationLabel;
  final double progress;
  final VoidCallback onTogglePlay;
  final ValueChanged<double> onSeek;
  final VoidCallback onSkipBack;
  final VoidCallback onSkipForward;
  final VoidCallback onFullscreen;
  final bool isFullscreen;
  final double centerIconSize;
  final double skipIconSize;
  final bool showBack;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: const Duration(milliseconds: 220),
        child: Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      ColorsManager.black.withValues(alpha: 0.45),
                      Colors.transparent,
                      Colors.transparent,
                      ColorsManager.black.withValues(alpha: 0.55),
                    ],
                    stops: const [0, 0.28, 0.62, 1],
                  ),
                ),
              ),
            ),
            if (showBack && onBack != null)
              PositionedDirectional(
                top: AppSizes.p12,
                start: AppSizes.p12,
                child: Material(
                  color: ColorsManager.black.withValues(alpha: 0.45),
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onBack,
                    child: SizedBox(
                      width: AppSizes.w(36),
                      height: AppSizes.w(36),
                      child: AppBackIcon(
                        color: ColorsManager.white,
                        size: AppSizes.sp20,
                      ),
                    ),
                  ),
                ),
              ),
            Directionality(
              textDirection: ui.TextDirection.ltr,
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _SkipButton(
                      asset: AssetsManager.skip15BackIcon,
                      size: skipIconSize,
                      onTap: interactive ? onSkipBack : null,
                    ),
                    SizedBox(width: AppSizes.p24),
                    InkWell(
                      onTap: interactive ? onTogglePlay : null,
                      customBorder: const CircleBorder(),
                      child: isPlaying
                          ? AppIcon(
                              Icons.pause_rounded,
                              size: centerIconSize,
                              color: ColorsManager.white,
                            )
                          : SvgPicture.asset(
                              AssetsManager.playFillMingcute,
                              width: centerIconSize,
                              height: centerIconSize,
                              matchTextDirection: false,
                            ),
                    ),
                    SizedBox(width: AppSizes.p24),
                    _SkipButton(
                      asset: AssetsManager.skip15ForwardIcon,
                      size: skipIconSize,
                      onTap: interactive ? onSkipForward : null,
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: AppSizes.p12,
              right: AppSizes.p12,
              bottom: AppSizes.p10,
              child: Directionality(
                textDirection: ui.TextDirection.ltr,
                child: Row(
                  children: [
                    Text(
                      positionLabel,
                      style: StylesManager.subtitleRegular(ColorsManager.white)
                          .copyWith(fontSize: AppSizes.sp11),
                    ),
                    Expanded(
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: AppSizes.h(3),
                          thumbShape: RoundSliderThumbShape(
                            enabledThumbRadius: AppSizes.w(5),
                          ),
                          overlayShape: RoundSliderOverlayShape(
                            overlayRadius: AppSizes.w(10),
                          ),
                          activeTrackColor: ColorsManager.white,
                          inactiveTrackColor:
                              ColorsManager.white.withValues(alpha: 0.35),
                          thumbColor: ColorsManager.white,
                        ),
                        child: Slider(
                          value: progress.clamp(0.0, 1.0),
                          onChanged: interactive ? onSeek : null,
                        ),
                      ),
                    ),
                    Text(
                      durationLabel,
                      style: StylesManager.subtitleRegular(ColorsManager.white)
                          .copyWith(fontSize: AppSizes.sp11),
                    ),
                    SizedBox(width: AppSizes.p8),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: interactive ? onFullscreen : null,
                        child: Padding(
                          padding: EdgeInsets.all(AppSizes.p4),
                          child: isFullscreen
                              ? Icon(
                                  Icons.fullscreen_exit_rounded,
                                  color: ColorsManager.white,
                                  size: AppSizes.sp22,
                                )
                              : SvgPicture.asset(
                                  AssetsManager.fullscreenIcon,
                                  width: AppSizes.sp16,
                                  height: AppSizes.sp16,
                                  matchTextDirection: false,
                                  colorFilter: const ColorFilter.mode(
                                    ColorsManager.white,
                                    BlendMode.srcIn,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BunnyFullscreenPage extends StatefulWidget {
  const _BunnyFullscreenPage({
    required this.playback,
    required this.isPlaying,
    required this.progress,
    required this.startSeconds,
    required this.onTogglePlay,
    required this.onSeek,
    required this.onSkipBack,
    required this.onSkipForward,
    required this.onProgress,
    required this.onClose,
    required this.formatDuration,
    this.onPlaybackPlay,
    this.onPlaybackPause,
  });

  final BunnyEmbedPlayback playback;
  final bool isPlaying;
  final double progress;
  final double startSeconds;
  final VoidCallback onTogglePlay;
  final ValueChanged<double> onSeek;
  final VoidCallback onSkipBack;
  final VoidCallback onSkipForward;
  final void Function(double progress, Duration position, Duration duration)
      onProgress;
  final VoidCallback onClose;
  final String Function(Duration) formatDuration;
  final VoidCallback? onPlaybackPlay;
  final VoidCallback? onPlaybackPause;

  @override
  State<_BunnyFullscreenPage> createState() => _BunnyFullscreenPageState();
}

class _BunnyFullscreenPageState extends State<_BunnyFullscreenPage> {
  final GlobalKey<BunnyStreamEmbedPlayerState> _playerKey =
      GlobalKey<BunnyStreamEmbedPlayerState>();

  bool _showControls = true;
  bool _localPlaying = false;
  Timer? _hideTimer;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  int _lastCaptureBlockGeneration = 0;

  static const _hideDelay = Duration(seconds: 3);

  @override
  void initState() {
    super.initState();
    _localPlaying = widget.isPlaying &&
        !ScreenProtectionService.instance.shouldBlockPlayback;
    _lastCaptureBlockGeneration =
        ScreenProtectionService.instance.captureBlockGeneration;
    ScreenProtectionService.instance.addListener(_onScreenProtectionChanged);
    if (_localPlaying) _scheduleHide();
  }

  void _onScreenProtectionChanged() {
    final service = ScreenProtectionService.instance;
    final generation = service.captureBlockGeneration;
    if (generation > _lastCaptureBlockGeneration) {
      _lastCaptureBlockGeneration = generation;
      unawaited(_playerKey.currentState?.pause() ?? Future<void>.value());
      if (_localPlaying) {
        setState(() => _localPlaying = false);
        _cancelHide();
        setState(() => _showControls = true);
      }
      if (widget.isPlaying) {
        widget.onTogglePlay();
      }
    }
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(covariant _BunnyFullscreenPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isPlaying != widget.isPlaying) {
      _localPlaying = widget.isPlaying &&
          !ScreenProtectionService.instance.shouldBlockPlayback;
      if (_localPlaying) {
        _scheduleHide();
      } else {
        _cancelHide();
        setState(() => _showControls = true);
      }
    }
  }

  @override
  void dispose() {
    ScreenProtectionService.instance.removeListener(_onScreenProtectionChanged);
    _cancelHide();
    super.dispose();
  }

  void _cancelHide() {
    _hideTimer?.cancel();
    _hideTimer = null;
  }

  void _scheduleHide() {
    _cancelHide();
    if (!_localPlaying) return;
    _hideTimer = Timer(_hideDelay, () {
      if (!mounted || !_localPlaying) return;
      setState(() => _showControls = false);
    });
  }

  void _setControlsVisible(bool visible) {
    _cancelHide();
    setState(() => _showControls = visible);
    if (visible && _localPlaying) _scheduleHide();
  }

  void _onSurfaceTap() {
    if (_showControls) {
      if (_localPlaying) _setControlsVisible(false);
    } else {
      _setControlsVisible(true);
    }
  }

  void _onInteract() {
    _setControlsVisible(true);
  }

  Future<void> _togglePlay() async {
    _onInteract();
    if (!_localPlaying &&
        ScreenProtectionService.instance.shouldBlockPlayback) {
      return;
    }
    widget.onTogglePlay();
    setState(() => _localPlaying = !_localPlaying);
    if (_localPlaying) {
      await _playerKey.currentState?.play();
      _scheduleHide();
    } else {
      await _playerKey.currentState?.pause();
      _cancelHide();
      setState(() => _showControls = true);
    }
  }

  Future<void> _seek(double value) async {
    _onInteract();
    widget.onSeek(value);
    await _playerKey.currentState?.seekToProgress(value);
  }

  Future<void> _skip(int seconds) async {
    _onInteract();
    if (seconds < 0) {
      widget.onSkipBack();
    } else {
      widget.onSkipForward();
    }
    await _playerKey.currentState?.seekBySeconds(seconds);
  }

  @override
  Widget build(BuildContext context) {
    final progress = _duration.inMilliseconds > 0
        ? (_position.inMilliseconds / _duration.inMilliseconds).clamp(0.0, 1.0)
        : widget.progress;

    return Scaffold(
      backgroundColor: ColorsManager.black,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(
              child: Offstage(
                offstage: ScreenProtectionService
                    .instance.shouldHideSensitiveContent,
                child: BunnyStreamEmbedPlayer(
                  key: _playerKey,
                  playback: widget.playback,
                  isPlaying: _localPlaying &&
                      !ScreenProtectionService.instance.shouldBlockPlayback,
                  progress: widget.progress,
                  startSeconds: widget.startSeconds,
                  onReady: () {},
                  onPlay: () {
                    if (ScreenProtectionService.instance.shouldBlockPlayback) {
                      unawaited(_playerKey.currentState?.pause());
                      return;
                    }
                    if (!_localPlaying) {
                      setState(() => _localPlaying = true);
                      _scheduleHide();
                    }
                    if (widget.onPlaybackPlay != null) {
                      widget.onPlaybackPlay!();
                    } else if (!widget.isPlaying) {
                      widget.onTogglePlay();
                    }
                  },
                  onPause: () {
                    if (_localPlaying) {
                      setState(() {
                        _localPlaying = false;
                        _showControls = true;
                      });
                      _cancelHide();
                    }
                    if (widget.onPlaybackPause != null) {
                      widget.onPlaybackPause!();
                    } else if (widget.isPlaying) {
                      widget.onTogglePlay();
                    }
                  },
                  onProgress: (p, pos, dur) {
                    setState(() {
                      _position = pos;
                      _duration = dur;
                    });
                    widget.onProgress(p, pos, dur);
                  },
                  onError: () {},
                ),
              ),
            ),
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _onSurfaceTap,
                child: const SizedBox.expand(),
              ),
            ),
            _PlayerControlsOverlay(
              visible: _showControls,
              isPlaying: _localPlaying,
              interactive: true,
              positionLabel: widget.formatDuration(_position),
              durationLabel: widget.formatDuration(_duration),
              progress: progress,
              onTogglePlay: _togglePlay,
              onSeek: _seek,
              onSkipBack: () => _skip(-15),
              onSkipForward: () => _skip(15),
              onFullscreen: widget.onClose,
              isFullscreen: true,
              centerIconSize: AppSizes.w(56),
              skipIconSize: AppSizes.w(44),
              showBack: true,
              onBack: widget.onClose,
            ),
          ],
        ),
      ),
    );
  }
}

/// Fullscreen surface that reuses the same [VideoPlayerController].
class _LessonVideoFullscreenPage extends StatefulWidget {
  const _LessonVideoFullscreenPage({
    required this.controller,
    required this.isPlaying,
    required this.onTogglePlay,
    required this.onSeek,
    required this.onSkipBack,
    required this.onSkipForward,
    required this.onClose,
    required this.formatDuration,
  });

  final VideoPlayerController controller;
  final bool isPlaying;
  final VoidCallback onTogglePlay;
  final ValueChanged<double> onSeek;
  final VoidCallback onSkipBack;
  final VoidCallback onSkipForward;
  final VoidCallback onClose;
  final String Function(Duration) formatDuration;

  @override
  State<_LessonVideoFullscreenPage> createState() =>
      _LessonVideoFullscreenPageState();
}

class _LessonVideoFullscreenPageState extends State<_LessonVideoFullscreenPage>
    with _SafeRebuild {
  bool _showControls = true;
  Timer? _hideTimer;

  static const _hideDelay = Duration(seconds: 3);

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTick);
    if (widget.isPlaying) _scheduleHide();
  }

  @override
  void didUpdateWidget(covariant _LessonVideoFullscreenPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isPlaying != widget.isPlaying) {
      if (widget.isPlaying) {
        _scheduleHide();
      } else {
        _cancelHide();
        _showControls = true;
        _rebuildAfterFrame();
      }
    }
  }

  @override
  void dispose() {
    _cancelHide();
    widget.controller.removeListener(_onTick);
    super.dispose();
  }

  void _onTick() {
    _rebuildAfterFrame();
  }

  void _cancelHide() {
    _hideTimer?.cancel();
    _hideTimer = null;
  }

  void _scheduleHide() {
    _cancelHide();
    if (!widget.isPlaying) return;
    _hideTimer = Timer(_hideDelay, () {
      if (!mounted || !widget.isPlaying) return;
      setState(() => _showControls = false);
    });
  }

  void _setControlsVisible(bool visible) {
    _cancelHide();
    setState(() => _showControls = visible);
    if (visible && widget.isPlaying) _scheduleHide();
  }

  void _onSurfaceTap() {
    if (_showControls) {
      if (widget.isPlaying) _setControlsVisible(false);
    } else {
      _setControlsVisible(true);
    }
  }

  void _onInteract(VoidCallback action) {
    _setControlsVisible(true);
    action();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final isPlaying = controller.value.isPlaying;
    final duration = controller.value.duration;
    final position = controller.value.position;
    final progress = duration.inMilliseconds > 0
        ? (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0)
        : 0.0;
    final aspect = controller.value.aspectRatio > 0
        ? controller.value.aspectRatio
        : 16 / 9;

    return Scaffold(
      backgroundColor: ColorsManager.black,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: AspectRatio(
                aspectRatio: aspect,
                child: IgnorePointer(child: VideoPlayer(controller)),
              ),
            ),
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _onSurfaceTap,
                child: const SizedBox.expand(),
              ),
            ),
            _PlayerControlsOverlay(
              visible: _showControls,
              isPlaying: isPlaying,
              interactive: true,
              positionLabel: widget.formatDuration(position),
              durationLabel: widget.formatDuration(duration),
              progress: progress,
              onTogglePlay: () => _onInteract(widget.onTogglePlay),
              onSeek: (v) => _onInteract(() => widget.onSeek(v)),
              onSkipBack: () => _onInteract(widget.onSkipBack),
              onSkipForward: () => _onInteract(widget.onSkipForward),
              onFullscreen: widget.onClose,
              isFullscreen: true,
              centerIconSize: AppSizes.w(56),
              skipIconSize: AppSizes.w(44),
              showBack: true,
              onBack: widget.onClose,
            ),
          ],
        ),
      ),
    );
  }
}

class _SkipButton extends StatelessWidget {
  const _SkipButton({
    required this.asset,
    required this.onTap,
    this.size,
  });

  final String asset;
  final VoidCallback? onTap;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final iconSize = size ?? AppSizes.w(40);
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: SvgPicture.asset(
        asset,
        width: iconSize,
        height: iconSize,
        matchTextDirection: false,
      ),
    );
  }
}
