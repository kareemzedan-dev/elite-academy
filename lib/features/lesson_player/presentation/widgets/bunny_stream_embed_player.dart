import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import 'package:elite_academy/core/config/bunny_stream_config.dart';
import 'package:elite_academy/core/security/screen_protection_service.dart';
import 'package:elite_academy/features/lesson_player/domain/entities/lesson_playback_source.dart';

/// Bunny Stream playback surface (Android + iOS).
///
/// Uses a single long-lived [WebViewController] created after the first frame,
/// with all platform calls awaited to avoid Pigeon InstanceManager channel races.
class BunnyStreamEmbedPlayer extends StatefulWidget {
  const BunnyStreamEmbedPlayer({
    super.key,
    required this.playback,
    required this.isPlaying,
    required this.progress,
    required this.onReady,
    required this.onPlay,
    required this.onPause,
    required this.onProgress,
    required this.onError,
    this.startSeconds = 0,
  });

  final BunnyEmbedPlayback playback;
  final bool isPlaying;
  final double progress;
  final VoidCallback onReady;
  final VoidCallback onPlay;
  final VoidCallback onPause;
  final void Function(double progress, Duration position, Duration duration)
      onProgress;
  final VoidCallback onError;
  final double startSeconds;

  @override
  State<BunnyStreamEmbedPlayer> createState() => BunnyStreamEmbedPlayerState();
}

class BunnyStreamEmbedPlayerState extends State<BunnyStreamEmbedPlayer> {
  WebViewController? _controller;
  int _bootstrapToken = 0;
  bool _ready = false;
  bool _loading = true;
  bool _failed = false;
  bool _ignoreParentPlaySync = false;
  bool _bootstrapping = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  String? _sessionKey;

  bool get isReady => _ready && !_failed;
  Duration get position => _position;
  Duration get duration => _duration;

  @override
  void initState() {
    super.initState();
    ScreenProtectionService.instance.addListener(_onScreenProtectionChanged);
    // Defer until after the first frame so the engine/plugin channels exist.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_bootstrap());
    });
  }

  void _onScreenProtectionChanged() {
    if (ScreenProtectionService.instance.shouldBlockPlayback) {
      unawaited(pause());
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    ScreenProtectionService.instance.removeListener(_onScreenProtectionChanged);
    _bootstrapToken++;
    unawaited(pause());
    _controller = null;
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant BunnyStreamEmbedPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextKey = _playbackKey(widget.playback);
    if (_sessionKey != nextKey) {
      unawaited(_bootstrap());
      return;
    }
    if (!_ready || _ignoreParentPlaySync || _bootstrapping) return;
    if (widget.isPlaying != oldWidget.isPlaying) {
      if (widget.isPlaying &&
          !ScreenProtectionService.instance.shouldBlockPlayback) {
        unawaited(play());
      } else {
        unawaited(pause());
      }
    }
  }

  String _playbackKey(BunnyEmbedPlayback playback) {
    if (playback.preferOfficialEmbed) {
      return 'embed:${playback.resolveEmbedUrl()}';
    }
    return 'hls:${playback.playlistUrl}|${playback.videoId}';
  }

  Future<void> _bootstrap() async {
    if (!mounted) return;
    final token = ++_bootstrapToken;
    final key = _playbackKey(widget.playback);
    _sessionKey = key;
    _bootstrapping = true;

    setState(() {
      _loading = true;
      _ready = false;
      _failed = false;
      _position = Duration.zero;
      _duration = Duration.zero;
      // Drop the old view before creating a new controller to avoid
      // overlapping Pigeon InstanceManager ownership.
      _controller = null;
    });

    // Let the previous platform view detach before creating a new one.
    await Future<void>.delayed(const Duration(milliseconds: 16));
    if (!mounted || token != _bootstrapToken) return;

    final start = widget.startSeconds > 0 ? widget.startSeconds : null;
    final useEmbed = widget.playback.preferOfficialEmbed;
    final playlist = widget.playback.playlistUrl?.trim();
    final embedUrl = useEmbed
        ? widget.playback.resolveEmbedUrl(startSeconds: start)
        : null;
    debugPrint('[VideoDebug] rawUrl=${widget.playback.playlistUrl}');
    debugPrint('[VideoDebug] provider=bunny');
    debugPrint('[VideoDebug] videoId=${widget.playback.videoId}');
    debugPrint('[VideoDebug] libraryId=${widget.playback.libraryId}');
    debugPrint('[VideoDebug] embedUrl=$embedUrl');
    debugPrint(
      '[VideoDebug] playerType=${useEmbed ? 'official-embed' : 'cdn-hls'}',
    );
    debugPrint('[VideoDebug] webviewUrl=${embedUrl ?? playlist}');
    debugPrint('[VideoDebug] loading');
    if (!useEmbed && (playlist == null || playlist.isEmpty)) {
      _bootstrapping = false;
      setState(() {
        _failed = true;
        _loading = false;
      });
      debugPrint('[VideoDebug] error=missing playlist and embed');
      widget.onError();
      return;
    }

    final html = useEmbed
        ? _buildEmbedHtml(
            widget.playback.resolveEmbedUrl(startSeconds: start),
            startSeconds: start ?? 0,
          )
        : _buildHlsHtml(
            playlist!,
            startSeconds: start,
            initialProgress: widget.progress,
          );

    debugPrint(
      '[BunnyPlayer] mode=${useEmbed ? 'official-embed' : 'cdn-hls'} '
      'videoId=${widget.playback.videoId} '
      'libraryId=${widget.playback.libraryId}',
    );

    try {
      final controller = await _createConfiguredController();
      if (!mounted || token != _bootstrapToken) return;

      await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      if (!mounted || token != _bootstrapToken) return;

      await controller.setBackgroundColor(const Color(0xFF000000));
      if (!mounted || token != _bootstrapToken) return;

      await controller.addJavaScriptChannel(
        'BunnyBridge',
        onMessageReceived: _onBridgeMessage,
      );
      if (!mounted || token != _bootstrapToken) return;

      await controller.setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            debugPrint('[VideoDebug] loading');
            debugPrint('[VideoDebug] webviewUrl=$url');
          },
          onPageFinished: (url) {
            debugPrint('[VideoDebug] loaded');
            debugPrint('[VideoDebug] webviewUrl=$url');
            if (!mounted || token != _bootstrapToken) return;
            setState(() => _loading = false);
          },
          onHttpError: (error) {
            debugPrint(
              '[VideoDebug] HTTP/status=${error.response?.statusCode} '
              'url=${error.request?.uri}',
            );
          },
          onWebResourceError: (error) {
            debugPrint(
              '[VideoDebug] error=${error.errorCode} ${error.description} '
              'type=${error.errorType} isForMainFrame=${error.isForMainFrame}',
            );
            debugPrint(
              '[BunnyPlayer] web error: ${error.errorCode} ${error.description}',
            );
            if (error.isForMainFrame != true) return;
            if (!mounted || token != _bootstrapToken) return;
            setState(() {
              _failed = true;
              _loading = false;
            });
            widget.onError();
          },
        ),
      );
      if (!mounted || token != _bootstrapToken) return;

      await controller.loadHtmlString(
        html,
        baseUrl: '${BunnyStreamConfig.playerOrigin}/',
      );
      if (!mounted || token != _bootstrapToken) return;

      setState(() {
        _controller = controller;
        _bootstrapping = false;
      });
    } on PlatformException catch (error, stack) {
      debugPrint('[BunnyPlayer] platform init failed: $error\n$stack');
      if (!mounted || token != _bootstrapToken) return;
      _bootstrapping = false;
      setState(() {
        _failed = true;
        _loading = false;
        _controller = null;
      });
      widget.onError();
    } catch (error, stack) {
      debugPrint('[BunnyPlayer] init failed: $error\n$stack');
      if (!mounted || token != _bootstrapToken) return;
      _bootstrapping = false;
      setState(() {
        _failed = true;
        _loading = false;
        _controller = null;
      });
      widget.onError();
    }
  }

  Future<WebViewController> _createConfiguredController() async {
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

    final platform = controller.platform;
    if (platform is AndroidWebViewController) {
      await AndroidWebViewController.enableDebugging(kDebugMode);
      await platform.setMediaPlaybackRequiresUserGesture(false);
      await platform.setMixedContentMode(
        MixedContentMode.compatibilityMode,
      );
    } else if (platform is WebKitWebViewController) {
      await platform.setAllowsBackForwardNavigationGestures(false);
    }

    return controller;
  }

  void _onBridgeMessage(JavaScriptMessage message) {
    try {
      final payload = jsonDecode(message.message);
      if (payload is! Map) return;

      // Prefer `type` (new contract); fall back to legacy `event`.
      final type = (payload['type'] ?? payload['event'])?.toString();
      switch (type) {
        case 'ready':
          _ready = true;
          _failed = false;
          _loading = false;
          widget.onReady();
          if (widget.isPlaying) {
            unawaited(play());
          }
          if (mounted) setState(() {});
        case 'resumed':
          final resumedSeconds = _readCurrentTimeSeconds(payload) ?? 0;
          final resumedDuration = _readDurationSeconds(payload) ?? 0;
          if (resumedSeconds > 0) {
            _position =
                Duration(milliseconds: (resumedSeconds * 1000).round());
          }
          if (resumedDuration > 0) {
            _duration =
                Duration(milliseconds: (resumedDuration * 1000).round());
          }
          final resumedProgress = resumedDuration > 0
              ? (resumedSeconds / resumedDuration).clamp(0.0, 1.0)
              : 0.0;
          debugPrint(
            '[Progress] restore/seek completed at ${resumedSeconds}s',
          );
          widget.onProgress(resumedProgress, _position, _duration);
          if (mounted) setState(() {});
        case 'play':
          debugPrint('[VideoDebug] play');
          widget.onPlay();
        case 'error':
          _failed = true;
          _loading = false;
          debugPrint('[VideoDebug] error=${payload['message'] ?? payload}');
          debugPrint('[VideoDebug] HTTP/status=${payload['http']}');
          widget.onError();
          if (mounted) setState(() {});
        case 'pause':
          widget.onPause();
        case 'ended':
          final endedDuration = _readDurationSeconds(payload) ??
              (_duration.inMilliseconds > 0
                  ? _duration.inMilliseconds / 1000.0
                  : 0.0);
          if (endedDuration > 0) {
            _duration = Duration(
              milliseconds: (endedDuration * 1000).round(),
            );
          }
          _position = _duration;
          // Signal completion via progress=1; Flutter treats >=0.995 as ended.
          widget.onProgress(1.0, _position, _duration);
          widget.onPause();
        case 'progress':
        case 'timeupdate':
          final seconds = _readCurrentTimeSeconds(payload) ?? 0;
          final durationSec = _readDurationSeconds(payload) ?? 0;
          _position = Duration(milliseconds: (seconds * 1000).round());
          if (durationSec > 0) {
            _duration =
                Duration(milliseconds: (durationSec * 1000).round());
          }
          final progress = durationSec > 0
              ? (seconds / durationSec).clamp(0.0, 1.0)
              : ((payload['progress'] as num?)?.toDouble() ?? 0)
                  .clamp(0.0, 1.0);
          widget.onProgress(progress, _position, _duration);
          if (mounted) setState(() {});
      }
    } catch (error) {
      debugPrint('[BunnyPlayer] bridge parse failed: $error');
    }
  }

  double? _readCurrentTimeSeconds(Map payload) {
    final value = payload['currentTime'] ?? payload['seconds'] ?? payload['time'];
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '');
  }

  double? _readDurationSeconds(Map payload) {
    final value = payload['duration'];
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '');
  }

  Future<void> play() async {
    if (ScreenProtectionService.instance.shouldBlockPlayback) {
      await pause();
      return;
    }
    await _run('window.__bunnyPlay && window.__bunnyPlay();');
  }

  Future<void> pause() async {
    await _run('window.__bunnyPause && window.__bunnyPause();');
  }

  Future<void> seekToProgress(double progress) async {
    final clamped = progress.clamp(0.0, 1.0);
    await _run(
      'window.__bunnySeekProgress && window.__bunnySeekProgress($clamped);',
    );
  }

  Future<void> seekBySeconds(int seconds) async {
    await _run('window.__bunnySeekBy && window.__bunnySeekBy($seconds);');
  }

  /// Uses the HTML5 / iframe fullscreen API on the existing WebView (no second
  /// WebViewController — avoids Pigeon InstanceManager teardown races).
  Future<void> enterHtmlFullscreen() async {
    await _run('window.__bunnyFullscreen && window.__bunnyFullscreen();');
  }

  Future<void> _run(String js) async {
    final controller = _controller;
    if (controller == null || !_ready || _bootstrapping) return;
    try {
      _ignoreParentPlaySync = true;
      await controller.runJavaScript(js);
    } on PlatformException catch (error) {
      debugPrint('[BunnyPlayer] js platform failed: $error');
    } catch (error) {
      debugPrint('[BunnyPlayer] js failed: $error');
    } finally {
      Future<void>.delayed(const Duration(milliseconds: 250), () {
        _ignoreParentPlaySync = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final hideForCapture =
        ScreenProtectionService.instance.shouldHideSensitiveContent;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (controller != null && !hideForCapture)
          WebViewWidget(
            controller: controller,
            gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{
              Factory<HorizontalDragGestureRecognizer>(
                HorizontalDragGestureRecognizer.new,
              ),
              Factory<VerticalDragGestureRecognizer>(
                VerticalDragGestureRecognizer.new,
              ),
              Factory<EagerGestureRecognizer>(EagerGestureRecognizer.new),
            },
          ),
        if (hideForCapture)
          const ColoredBox(color: Colors.black)
        else if (_loading || controller == null)
          const ColoredBox(
            color: Colors.black,
            child: Center(
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2.5,
              ),
            ),
          ),
      ],
    );
  }

  String _buildEmbedHtml(String embedUrl, {double startSeconds = 0}) {
    final safeUrl = _escapeHtmlAttr(embedUrl);
    final startAt = startSeconds > 0 ? startSeconds : 0;
    return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
  <style>
    html, body { margin:0; padding:0; width:100%; height:100%; background:#000; overflow:hidden; }
    iframe { border:0; width:100%; height:100%; }
  </style>
</head>
<body>
  <iframe
    id="bunny-stream-embed"
    src="$safeUrl"
    allow="accelerometer; gyroscope; autoplay; encrypted-media; picture-in-picture; fullscreen"
    allowfullscreen
  ></iframe>
  <script src="https://assets.mediadelivery.net/playerjs/player-0.1.0.min.js"></script>
  <script>
    (function () {
      function post(payload) {
        try { BunnyBridge.postMessage(JSON.stringify(payload)); } catch (e) {}
      }
      function emitProgress(currentTime, duration) {
        var d = (typeof duration === 'number' && isFinite(duration) && duration > 0) ? duration : 0;
        var t = (typeof currentTime === 'number' && isFinite(currentTime)) ? Math.max(0, currentTime) : 0;
        if (d > 0 && t > d) t = d;
        var progress = d > 0 ? (t / d) : 0;
        post({
          type: 'progress',
          event: 'progress',
          currentTime: t,
          duration: d,
          progress: progress,
          seconds: t
        });
      }

      var iframe = document.getElementById('bunny-stream-embed');
      var player = new playerjs.Player(iframe);
      var lastDuration = 0;
      var lastTime = 0;
      var pollTimer = null;
      var startAt = $startAt;
      var didResumeSeek = false;
      var resumeSettleIgnores = 0;

      function startPolling() {
        if (pollTimer) return;
        pollTimer = setInterval(function () {
          try {
            player.getDuration(function (duration) {
              if (typeof duration === 'number' && duration > 0) lastDuration = duration;
              player.getCurrentTime(function (current) {
                if (typeof current === 'number' && isFinite(current)) {
                  // Ignore early 0 reads while resume seek is settling.
                  if (didResumeSeek && startAt > 1 && current + 2 < startAt && resumeSettleIgnores < 12) {
                    resumeSettleIgnores++;
                    return;
                  }
                  lastTime = current;
                }
                emitProgress(lastTime, lastDuration);
              });
            });
          } catch (e) {}
        }, 500);
      }

      function applyResumeSeek() {
        if (didResumeSeek || !(startAt > 0)) return;
        if (!(lastDuration > 0) || startAt >= lastDuration - 0.5) return;
        didResumeSeek = true;
        try {
          player.setCurrentTime(startAt);
          lastTime = startAt;
          post({
            type: 'resumed',
            event: 'resumed',
            currentTime: startAt,
            duration: lastDuration,
            progress: lastDuration > 0 ? (startAt / lastDuration) : 0,
            seconds: startAt
          });
          emitProgress(startAt, lastDuration);
        } catch (e) {}
      }

      player.on('ready', function () {
        post({ type: 'ready', event: 'ready' });
        player.on('play', function () {
          post({ type: 'play', event: 'play' });
          startPolling();
        });
        player.on('pause', function () {
          post({ type: 'pause', event: 'pause' });
          try {
            player.getCurrentTime(function (current) {
              if (typeof current === 'number') {
                if (!(didResumeSeek && startAt > 1 && current + 2 < startAt)) {
                  lastTime = current;
                }
              }
              emitProgress(lastTime, lastDuration);
            });
          } catch (e) {}
        });
        player.on('ended', function () {
          post({ type: 'ended', event: 'ended', currentTime: lastDuration, duration: lastDuration, progress: 1 });
          emitProgress(lastDuration, lastDuration);
        });
        player.on('error', function () { post({ type: 'error', event: 'error' }); });
        player.on('timeupdate', function (data) {
          var seconds = 0;
          var duration = lastDuration;
          if (typeof data === 'number') {
            seconds = data;
          } else if (data) {
            seconds = (data.seconds != null) ? data.seconds : ((data.currentTime != null) ? data.currentTime : 0);
            duration = (data.duration != null) ? data.duration : lastDuration;
          }
          if (duration > 0) lastDuration = duration;

          // Seek first; never emit the pre-seek 0 that used to wipe Flutter state.
          if (!didResumeSeek && startAt > 0) {
            applyResumeSeek();
            return;
          }
          if (didResumeSeek && startAt > 1 && seconds + 2 < startAt && resumeSettleIgnores < 12) {
            resumeSettleIgnores++;
            return;
          }

          lastTime = seconds;
          emitProgress(seconds, lastDuration);
        });
        player.getDuration(function (duration) {
          if (typeof duration === 'number' && duration > 0) {
            lastDuration = duration;
            applyResumeSeek();
            emitProgress(didResumeSeek ? Math.max(lastTime, startAt) : lastTime, duration);
          }
        });
        startPolling();
      });

      window.__bunnyPlay = function () { player.play(); };
      window.__bunnyPause = function () { player.pause(); };
      window.__bunnySeekProgress = function (progress) {
        if (!lastDuration || lastDuration <= 0) return;
        var next = Math.max(0, Math.min(1, progress)) * lastDuration;
        player.setCurrentTime(next);
        lastTime = next;
        emitProgress(next, lastDuration);
      };
      window.__bunnySeekBy = function (delta) {
        player.getCurrentTime(function (current) {
          var next = (current || 0) + (delta || 0);
          if (lastDuration > 0) next = Math.max(0, Math.min(lastDuration, next));
          else next = Math.max(0, next);
          player.setCurrentTime(next);
          lastTime = next;
          emitProgress(next, lastDuration);
        });
      };
      window.__bunnyFullscreen = function () {
        var el = iframe;
        var req = el.requestFullscreen || el.webkitRequestFullscreen || el.msRequestFullscreen;
        if (req) req.call(el);
      };
    })();
  </script>
</body>
</html>
''';
  }

  String _buildHlsHtml(
    String playlistUrl, {
    double? startSeconds,
    double initialProgress = 0,
  }) {
    final safeUrl = jsonEncode(playlistUrl);
    final start = startSeconds ?? 0;
    final progress = initialProgress.clamp(0.0, 1.0);
    return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
  <script src="https://cdn.jsdelivr.net/npm/hls.js@1.5.17/dist/hls.min.js"></script>
  <style>
    html, body { margin:0; padding:0; width:100%; height:100%; background:#000; overflow:hidden; }
    video { width:100%; height:100%; object-fit:contain; background:#000; }
  </style>
</head>
<body>
  <video id="bunny-video" playsinline webkit-playsinline controlsList="nodownload"></video>
  <script>
    (function () {
      function post(payload) {
        try { BunnyBridge.postMessage(JSON.stringify(payload)); } catch (e) {}
      }

      function emitProgress(currentTime, duration) {
        var d = (typeof duration === 'number' && isFinite(duration) && duration > 0) ? duration : 0;
        var t = (typeof currentTime === 'number' && isFinite(currentTime)) ? Math.max(0, currentTime) : 0;
        if (d > 0 && t > d) t = d;
        var progress = d > 0 ? (t / d) : 0;
        post({
          type: 'progress',
          event: 'progress',
          currentTime: t,
          duration: d,
          progress: progress,
          seconds: t
        });
      }

      var video = document.getElementById('bunny-video');
      var src = $safeUrl;
      var startAt = $start;
      var startProgress = $progress;
      var lastDuration = 0;
      var didInitialSeek = false;
      var resumeSettleIgnores = 0;
      var readySent = false;
      var pollTimer = null;

      function emitReady() {
        if (readySent) return;
        readySent = true;
        post({ type: 'ready', event: 'ready' });
      }

      function emitTime() {
        var seconds = video.currentTime || 0;
        var duration = video.duration || lastDuration || 0;
        if (isFinite(duration) && duration > 0) lastDuration = duration;
        var target = startAt > 0 ? startAt : (startProgress > 0 ? startProgress * (lastDuration || 0) : 0);
        if (didInitialSeek && target > 1 && seconds + 2 < target && resumeSettleIgnores < 12) {
          resumeSettleIgnores++;
          return;
        }
        emitProgress(seconds, lastDuration || 0);
      }

      function startPolling() {
        if (pollTimer) return;
        pollTimer = setInterval(emitTime, 500);
      }

      function applyInitialSeek() {
        if (didInitialSeek) return;
        if (!isFinite(video.duration) || video.duration <= 0) return;
        didInitialSeek = true;
        lastDuration = video.duration;
        var target = startAt > 0 ? startAt : (startProgress > 0 ? startProgress * video.duration : 0);
        if (target > 0 && target < video.duration - 0.5) {
          try { video.currentTime = target; } catch (e) {}
          post({
            type: 'resumed',
            event: 'resumed',
            currentTime: target,
            duration: video.duration,
            progress: target / video.duration,
            seconds: target
          });
          emitProgress(target, video.duration);
          return;
        }
        emitTime();
      }

      video.addEventListener('play', function () {
        post({ type: 'play', event: 'play' });
        startPolling();
      });
      video.addEventListener('pause', function () {
        post({ type: 'pause', event: 'pause' });
        emitTime();
      });
      video.addEventListener('ended', function () {
        post({ type: 'ended', event: 'ended', currentTime: lastDuration, duration: lastDuration, progress: 1 });
        emitProgress(lastDuration, lastDuration);
      });
      video.addEventListener('timeupdate', emitTime);
      video.addEventListener('loadedmetadata', function () {
        applyInitialSeek();
        emitReady();
        startPolling();
      });
      video.addEventListener('error', function () {
        var err = video.error;
        post({
          type: 'error',
          event: 'error',
          message: err ? String(err.code) + ' ' + (err.message || '') : 'video-error',
          http: err && err.code
        });
      });

      if (window.Hls && Hls.isSupported()) {
        var hls = new Hls({ enableWorker: true });
        hls.loadSource(src);
        hls.attachMedia(video);
        hls.on(Hls.Events.MANIFEST_PARSED, function () {
          applyInitialSeek();
          emitReady();
          startPolling();
        });
        hls.on(Hls.Events.ERROR, function (event, data) {
          var code = data && data.response && data.response.code;
          var details = data && data.details;
          if (!(data && data.fatal)) return;
          post({
            type: 'error',
            event: 'error',
            message: details || 'hls-error',
            http: code,
            fatal: true
          });
        });
      } else if (video.canPlayType('application/vnd.apple.mpegurl')) {
        video.src = src;
      } else {
        post({ type: 'error', event: 'error' });
      }

      window.__bunnyPlay = function () { video.play().catch(function () {}); };
      window.__bunnyPause = function () { video.pause(); };
      window.__bunnySeekProgress = function (progress) {
        if (!isFinite(video.duration) || video.duration <= 0) return;
        video.currentTime = Math.max(0, Math.min(1, progress)) * video.duration;
        emitTime();
      };
      window.__bunnySeekBy = function (delta) {
        var next = (video.currentTime || 0) + (delta || 0);
        if (isFinite(video.duration) && video.duration > 0) {
          next = Math.max(0, Math.min(video.duration, next));
        } else {
          next = Math.max(0, next);
        }
        video.currentTime = next;
        emitTime();
      };
      window.__bunnyFullscreen = function () {
        var el = video;
        var req = el.requestFullscreen || el.webkitRequestFullscreen || el.webkitEnterFullscreen;
        if (req) req.call(el);
      };
    })();
  </script>
</body>
</html>
''';
  }
}

String _escapeHtmlAttr(String input) {
  return input
      .replaceAll('&', '&amp;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&#39;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;');
}
