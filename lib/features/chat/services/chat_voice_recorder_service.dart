import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

class ChatVoiceRecording {
  const ChatVoiceRecording({
    required this.filePath,
    required this.durationSeconds,
  });

  final String filePath;
  final double durationSeconds;
}

class ChatVoiceRecorderService {
  ChatVoiceRecorderService();

  final AudioRecorder _recorder = AudioRecorder();
  DateTime? _startedAt;
  String? _path;
  Timer? _ticker;

  final _elapsedController = StreamController<Duration>.broadcast();

  Stream<Duration> get elapsedChanges => _elapsedController.stream;
  bool get isRecording => _startedAt != null;

  Future<bool> ensureMicPermission() async {
    final status = await Permission.microphone.request();
    debugPrint('[ChatVoice] mic permission=$status');
    return status.isGranted;
  }

  Future<void> start() async {
    final allowed = await ensureMicPermission();
    if (!allowed) {
      throw StateError('Microphone permission denied');
    }
    if (await _recorder.isRecording()) {
      await _recorder.stop();
    }

    final dir = await getTemporaryDirectory();
    final filePath = p.join(
      dir.path,
      'chat_voice_${DateTime.now().millisecondsSinceEpoch}.m4a',
    );
    _path = filePath;
    _startedAt = DateTime.now();
    _elapsedController.add(Duration.zero);
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 200), (_) {
      final start = _startedAt;
      if (start == null) return;
      _elapsedController.add(DateTime.now().difference(start));
    });

    debugPrint('[ChatVoice] start path=$filePath');
    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: 128000,
        sampleRate: 44100,
      ),
      path: filePath,
    );
  }

  Future<ChatVoiceRecording?> stop() async {
    _ticker?.cancel();
    _ticker = null;
    final started = _startedAt;
    _startedAt = null;
    final path = await _recorder.stop() ?? _path;
    _path = null;
    if (path == null || path.isEmpty) return null;
    final file = File(path);
    if (!await file.exists() || await file.length() == 0) {
      debugPrint('[ChatVoice] empty recording');
      return null;
    }
    final seconds = started == null
        ? 0.0
        : DateTime.now().difference(started).inMilliseconds / 1000.0;
    debugPrint('[ChatVoice] stop path=$path duration=$seconds');
    return ChatVoiceRecording(
      filePath: path,
      durationSeconds: seconds < 0.5 ? 0.5 : seconds,
    );
  }

  Future<void> cancel() async {
    debugPrint('[ChatVoice] cancel');
    _ticker?.cancel();
    _ticker = null;
    _startedAt = null;
    final path = await _recorder.stop() ?? _path;
    _path = null;
    if (path != null) {
      try {
        final file = File(path);
        if (await file.exists()) await file.delete();
      } catch (_) {}
    }
  }

  Future<void> dispose() async {
    await cancel();
    await _recorder.dispose();
    await _elapsedController.close();
  }
}
