import 'package:flutter/material.dart';
import 'package:elite_academy/features/lesson_player/domain/entities/lesson_player_data.dart';
import 'package:elite_academy/features/lesson_player/domain/lesson_player_demo_data.dart';

class LessonPlayerViewModel extends ChangeNotifier {
  LessonPlayerViewModel({LessonPlayerData? data})
      : data = data ?? LessonPlayerDemoData.demo;

  final LessonPlayerData data;

  LessonPlayerTab _tab = LessonPlayerTab.about;
  bool _isPlaying = false;
  double _playbackProgress = 0.68;
  String _noteDraft = '';
  String _questionDraft = '';
  final List<LessonNote> _localNotes = [];

  LessonPlayerTab get tab => _tab;
  bool get isPlaying => _isPlaying;
  double get playbackProgress => _playbackProgress;
  String get noteDraft => _noteDraft;
  String get questionDraft => _questionDraft;

  List<LessonNote> get notes => [...data.notes, ..._localNotes];

  void selectTab(LessonPlayerTab value) {
    if (_tab == value) return;
    _tab = value;
    notifyListeners();
  }

  void togglePlay() {
    _isPlaying = !_isPlaying;
    notifyListeners();
  }

  void seekTo(double value) {
    _playbackProgress = value.clamp(0.0, 1.0);
    notifyListeners();
  }

  void skipBySeconds(int seconds) {
    final delta = seconds / (9 * 60 + 28);
    seekTo(_playbackProgress + delta);
  }

  void setNoteDraft(String value) {
    _noteDraft = value;
    notifyListeners();
  }

  void setQuestionDraft(String value) {
    _questionDraft = value;
    notifyListeners();
  }

  bool get canSaveNote => _noteDraft.trim().isNotEmpty;
  bool get canSendQuestion => _questionDraft.trim().isNotEmpty;

  void saveNote() {
    if (!canSaveNote) return;
    _localNotes.insert(
      0,
      LessonNote(
        id: 'local-${DateTime.now().millisecondsSinceEpoch}',
        bodyText: _noteDraft.trim(),
        timeKey: 'lesson_player_note_time_now',
      ),
    );
    _noteDraft = '';
    notifyListeners();
  }

  void clearQuestionDraft() {
    _questionDraft = '';
    notifyListeners();
  }
}
