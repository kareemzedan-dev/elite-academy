import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

/// Ensures only one chat voice/audio item plays at a time.
class ChatAudioPlayerService {
  ChatAudioPlayerService() {
    _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        debugPrint('[ChatAudio] completed id=$_activeId');
        _activeId = null;
        _positionController.add((null, Duration.zero, Duration.zero));
      }
    });
    _player.positionStream.listen((position) {
      final id = _activeId;
      if (id == null) return;
      _positionController.add((id, position, _player.duration ?? Duration.zero));
    });
  }

  final AudioPlayer _player = AudioPlayer();
  String? _activeId;

  final _positionController =
      StreamController<(String? id, Duration position, Duration duration)>.broadcast();

  Stream<(String? id, Duration position, Duration duration)> get positionChanges =>
      _positionController.stream;

  String? get activeId => _activeId;
  bool get isPlaying => _player.playing;

  Future<void> toggle(String messageId, String url) async {
    debugPrint('[ChatAudio] toggle id=$messageId url=$url');
    if (_activeId == messageId && _player.playing) {
      await pause();
      return;
    }
    if (_activeId == messageId && !_player.playing) {
      await _player.play();
      return;
    }
    await play(messageId, url);
  }

  Future<void> play(String messageId, String url) async {
    try {
      await _player.stop();
      _activeId = messageId;
      debugPrint('[ChatAudio] play id=$messageId');
      await _player.setUrl(url);
      await _player.play();
    } catch (e) {
      debugPrint('[ChatAudio] play error $e');
      _activeId = null;
      rethrow;
    }
  }

  Future<void> pause() async {
    debugPrint('[ChatAudio] pause id=$_activeId');
    await _player.pause();
  }

  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  Future<void> stop() async {
    debugPrint('[ChatAudio] stop');
    _activeId = null;
    await _player.stop();
    _positionController.add((null, Duration.zero, Duration.zero));
  }

  Future<void> dispose() async {
    await stop();
    await _player.dispose();
    await _positionController.close();
  }
}
