import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/features/learning/domain/usecases/create_lesson_note_usecase.dart';
import 'package:elite_academy/features/learning/domain/usecases/create_lesson_question_usecase.dart';
import 'package:elite_academy/features/learning/domain/usecases/get_lesson_notes_usecase.dart';
import 'package:elite_academy/features/learning/domain/usecases/get_lesson_questions_usecase.dart';
import 'package:elite_academy/features/learning/domain/usecases/get_lesson_usecase.dart';
import 'package:elite_academy/features/learning/domain/usecases/report_lesson_progress_usecase.dart';
import 'package:elite_academy/features/lesson_player/domain/entities/lesson_player_data.dart';
import 'package:elite_academy/features/lesson_player/domain/mappers/lesson_to_player_mapper.dart';

sealed class LessonPlayerUiState extends Equatable {
  const LessonPlayerUiState();
}

final class LessonPlayerLoading extends LessonPlayerUiState {
  const LessonPlayerLoading();

  @override
  List<Object?> get props => [];
}

final class LessonPlayerError extends LessonPlayerUiState {
  const LessonPlayerError({required this.failure});

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

final class LessonPlayerReady extends LessonPlayerUiState {
  const LessonPlayerReady({
    required this.data,
    required this.lessonId,
    this.tab = LessonPlayerTab.about,
    this.isPlaying = false,
    this.playbackProgress = 0,
    this.positionSeconds = 0,
    this.durationSeconds = 0,
    this.isCompleted = false,
    this.noteDraft = '',
    this.questionDraft = '',
    this.isFreeTrial = false,
    this.isSubmittingQuestion = false,
    this.isSubmittingNote = false,
    this.questionFailure,
    this.noteFailure,
  });

  final LessonPlayerData data;
  final String lessonId;
  final LessonPlayerTab tab;
  final bool isPlaying;

  /// 0.0–1.0 from real playback (`currentTime / duration`).
  final double playbackProgress;

  /// Current playback position in seconds (source of truth from player).
  final int positionSeconds;

  /// Actual video duration in seconds when known from the player;
  /// otherwise lesson metadata duration.
  final int durationSeconds;

  final bool isCompleted;
  final String noteDraft;
  final String questionDraft;
  final bool isFreeTrial;
  final bool isSubmittingQuestion;
  final bool isSubmittingNote;
  final Failure? questionFailure;
  final Failure? noteFailure;

  List<LessonNote> get notes => data.notes;

  String get positionLabel => formatClock(positionSeconds);

  String get durationLabel => formatClock(durationSeconds);

  int get progressPercent => (displayProgress * 100).round();

  /// Completed lessons always display 100%.
  double get displayProgress =>
      isCompleted ? 1.0 : playbackProgress.clamp(0.0, 1.0);

  bool get canSaveNote =>
      noteDraft.trim().isNotEmpty &&
      noteDraft.trim().length <= 1000 &&
      !isSubmittingNote;

  bool get canSendQuestion =>
      questionDraft.trim().isNotEmpty &&
      questionDraft.trim().length <= 1000 &&
      !isSubmittingQuestion;

  /// Resume offset for Bunny/WebView (seconds).
  double get resumeStartSeconds {
    if (isCompleted) return 0;
    if (positionSeconds > 0) return positionSeconds.toDouble();
    if (durationSeconds > 0 && playbackProgress > 0 && playbackProgress < 0.95) {
      return playbackProgress * durationSeconds;
    }
    return 0;
  }

  LessonPlayerReady copyWith({
    LessonPlayerData? data,
    LessonPlayerTab? tab,
    bool? isPlaying,
    double? playbackProgress,
    int? positionSeconds,
    int? durationSeconds,
    bool? isCompleted,
    String? noteDraft,
    String? questionDraft,
    bool? isFreeTrial,
    bool? isSubmittingQuestion,
    bool? isSubmittingNote,
    Failure? questionFailure,
    Failure? noteFailure,
    bool clearQuestionFailure = false,
    bool clearNoteFailure = false,
  }) {
    return LessonPlayerReady(
      data: data ?? this.data,
      lessonId: lessonId,
      tab: tab ?? this.tab,
      isPlaying: isPlaying ?? this.isPlaying,
      playbackProgress: playbackProgress ?? this.playbackProgress,
      positionSeconds: positionSeconds ?? this.positionSeconds,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      isCompleted: isCompleted ?? this.isCompleted,
      noteDraft: noteDraft ?? this.noteDraft,
      questionDraft: questionDraft ?? this.questionDraft,
      isFreeTrial: isFreeTrial ?? this.isFreeTrial,
      isSubmittingQuestion: isSubmittingQuestion ?? this.isSubmittingQuestion,
      isSubmittingNote: isSubmittingNote ?? this.isSubmittingNote,
      questionFailure: clearQuestionFailure
          ? null
          : (questionFailure ?? this.questionFailure),
      noteFailure:
          clearNoteFailure ? null : (noteFailure ?? this.noteFailure),
    );
  }

  @override
  List<Object?> get props => [
        data,
        lessonId,
        tab,
        isPlaying,
        playbackProgress,
        positionSeconds,
        durationSeconds,
        isCompleted,
        noteDraft,
        questionDraft,
        isFreeTrial,
        isSubmittingQuestion,
        isSubmittingNote,
        questionFailure,
        noteFailure,
      ];

  static String formatClock(int totalSeconds) {
    final safe = totalSeconds < 0 ? 0 : totalSeconds;
    final minutes = safe ~/ 60;
    final seconds = safe % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}

class LessonPlayerCubit extends Cubit<LessonPlayerUiState> {
  LessonPlayerCubit({
    required GetLessonUseCase getLessonUseCase,
    required ReportLessonProgressUseCase reportLessonProgressUseCase,
    required GetLessonQuestionsUseCase getLessonQuestionsUseCase,
    required CreateLessonQuestionUseCase createLessonQuestionUseCase,
    required GetLessonNotesUseCase getLessonNotesUseCase,
    required CreateLessonNoteUseCase createLessonNoteUseCase,
    required this.lessonId,
    this.isFreeTrial = false,
    LessonPlayerData? initialData,
  })  : _getLessonUseCase = getLessonUseCase,
        _reportLessonProgressUseCase = reportLessonProgressUseCase,
        _getLessonQuestionsUseCase = getLessonQuestionsUseCase,
        _createLessonQuestionUseCase = createLessonQuestionUseCase,
        _getLessonNotesUseCase = getLessonNotesUseCase,
        _createLessonNoteUseCase = createLessonNoteUseCase,
        super(
          initialData != null
              ? LessonPlayerReady(
                  data: initialData,
                  lessonId: lessonId,
                  playbackProgress: initialData.progress,
                  positionSeconds: _secondsFromLabel(initialData.positionLabel),
                  durationSeconds:
                      _secondsFromLabel(initialData.durationTotalLabel),
                  isCompleted: initialData.progress >= 0.95,
                  isFreeTrial: isFreeTrial,
                )
              : const LessonPlayerLoading(),
        );

  final GetLessonUseCase _getLessonUseCase;
  final ReportLessonProgressUseCase _reportLessonProgressUseCase;
  final GetLessonQuestionsUseCase _getLessonQuestionsUseCase;
  final CreateLessonQuestionUseCase _createLessonQuestionUseCase;
  final GetLessonNotesUseCase _getLessonNotesUseCase;
  final CreateLessonNoteUseCase _createLessonNoteUseCase;
  final String lessonId;
  final bool isFreeTrial;

  DateTime? _lastProgressReportAt;
  DateTime? _lastUiLogAt;
  bool _reportInFlight = false;
  bool _persistQueued = false;
  bool _exitFlushDone = false;
  bool _resumeSettled = true;
  bool _userScrubbed = false;
  int _backendResumeSeconds = 0;
  int _trustedPositionSeconds = 0;
  int _lastPostedPosition = -1;
  int _nearTargetStreak = 0;
  Timer? _pausePersistTimer;

  /// Periodic backend sync while watching (10–15s per product requirements).
  static const _persistInterval = Duration(seconds: 12);

  /// Backend completion is `isCompleted` only. Treat as complete at natural
  /// end (Bunny `ended` / progress ≈ 1), not an arbitrary 98% early mark.
  static const _completionProgress = 0.995;

  /// Only POST when position advanced by at least this many seconds.
  static const _minPositionDeltaSeconds = 3;

  /// Persist after a pause only if it lasts this long (ignores brief pauses).
  static const _significantPauseDelay = Duration(seconds: 3);

  Future<void> load() async {
    if (lessonId.isEmpty) {
      emit(
        const LessonPlayerError(
          failure: UnknownFailure(message: 'Missing lesson id'),
        ),
      );
      return;
    }

    emit(const LessonPlayerLoading());

    final result = await _getLessonUseCase(lessonId);

    await result.fold(
      onFailure: (failure) async {
        emit(LessonPlayerError(failure: failure));
      },
      onSuccess: (lesson) async {
        var data = LessonToPlayerMapper.map(lesson);

        final notesResult = await _getLessonNotesUseCase(lessonId);
        notesResult.fold(
          onFailure: (_) {},
          onSuccess: (notes) {
            data = data.copyWith(
              notes: [for (final n in notes) LessonToPlayerMapper.mapNote(n)],
            );
          },
        );

        final questionsResult = await _getLessonQuestionsUseCase(lessonId);
        questionsResult.fold(
          onFailure: (_) {},
          onSuccess: (questions) {
            data = data.copyWith(
              questions: [
                for (final q in questions)
                  LessonToPlayerMapper.mapQuestion(q),
              ],
            );
          },
        );

        final metadataDuration =
            ((lesson.durationMinutes ?? 0) * 60).round();
        final isCompleted = lesson.isCompleted;
        final savedPosition = lesson.lastPositionSeconds < 0
            ? 0
            : lesson.lastPositionSeconds;
        final positionSeconds = isCompleted
            ? (metadataDuration > 0 ? metadataDuration : savedPosition)
            : (metadataDuration > 0
                ? savedPosition.clamp(0, metadataDuration)
                : savedPosition);
        final progress = isCompleted
            ? 1.0
            : (metadataDuration > 0
                ? (positionSeconds / metadataDuration).clamp(0.0, 1.0)
                : data.progress);

        // Protect resume: ignore early Bunny ticks at 0 until seek lands.
        _backendResumeSeconds = isCompleted ? 0 : positionSeconds;
        _trustedPositionSeconds = positionSeconds;
        _lastPostedPosition = -1;
        _nearTargetStreak = 0;
        _resumeSettled = _backendResumeSeconds <= 1 || isCompleted;
        _userScrubbed = false;
        _exitFlushDone = false;
        _lastProgressReportAt = null;
        _cancelPausePersistTimer();

        debugPrint('[Progress] lessonId=$lessonId');
        debugPrint(
          '[Progress] backend saved position=$savedPosition '
          'isCompleted=$isCompleted',
        );

        emit(
          LessonPlayerReady(
            data: data.copyWith(
              progress: progress,
              positionLabel: LessonPlayerReady.formatClock(positionSeconds),
              durationTotalLabel:
                  LessonPlayerReady.formatClock(metadataDuration),
              durationLabelKey:
                  LessonPlayerReady.formatClock(metadataDuration),
            ),
            lessonId: lessonId,
            playbackProgress: progress,
            positionSeconds: positionSeconds,
            durationSeconds: metadataDuration,
            isCompleted: isCompleted,
            isFreeTrial: isFreeTrial,
          ),
        );
      },
    );
  }

  void selectTab(LessonPlayerTab value) {
    final current = state;
    if (current is! LessonPlayerReady || current.tab == value) return;
    emit(current.copyWith(tab: value));
  }

  void togglePlay() {
    final current = state;
    if (current is! LessonPlayerReady) return;
    emit(current.copyWith(isPlaying: !current.isPlaying));
  }

  void onPlaybackPlay() {
    final current = state;
    if (current is! LessonPlayerReady) return;
    _cancelPausePersistTimer();
    debugPrint(
      '[ProgressDebug] BUNNY/PLAYBACK START '
      'lessonId=${current.lessonId} '
      'currentPosition=${current.positionSeconds} '
      'duration=${current.durationSeconds} '
      'isFreeTrial=${current.isFreeTrial || isFreeTrial}',
    );
    if (!current.isPlaying) {
      emit(current.copyWith(isPlaying: true));
    }
  }

  void onPlaybackPause() {
    final current = state;
    if (current is! LessonPlayerReady) return;
    if (current.isPlaying) {
      emit(current.copyWith(isPlaying: false));
    }
    _scheduleSignificantPausePersist(reason: 'pause');
  }

  void pausePlayback() {
    final current = state;
    if (current is! LessonPlayerReady || !current.isPlaying) return;
    emit(current.copyWith(isPlaying: false));
    _scheduleSignificantPausePersist(reason: 'pause');
  }

  /// Called from Bunny/WebView/direct player with real clock values.
  void onPlaybackProgress({
    required double currentTimeSeconds,
    required double durationSeconds,
    required double progress,
    bool ended = false,
  }) {
    final current = state;
    if (current is! LessonPlayerReady) return;

    final duration = durationSeconds.isFinite && durationSeconds > 0
        ? durationSeconds.round()
        : current.durationSeconds;
    final rawPosition = currentTimeSeconds.isFinite
        ? currentTimeSeconds.round()
        : current.positionSeconds;
    final position = duration > 0
        ? rawPosition.clamp(0, duration)
        : (rawPosition < 0 ? 0 : rawPosition);

    debugPrint(
      '[Progress] Bunny current position=$position '
      '(duration=$duration ended=$ended)',
    );

    // Ignore pre-seek / post-seek 0 ticks so we never wipe backend resume.
    if (!ended && !_resumeSettled && _backendResumeSeconds > 1) {
      if (position + 3 >= _backendResumeSeconds) {
        _nearTargetStreak++;
        if (_nearTargetStreak >= 2) {
          _resumeSettled = true;
          debugPrint(
            '[Progress] restore/seek completed at position=$position '
            '(target=$_backendResumeSeconds)',
          );
        }
      } else {
        _nearTargetStreak = 0;
        if (duration > 0 && duration != current.durationSeconds) {
          emit(
            current.copyWith(
              durationSeconds: duration,
              data: current.data.copyWith(
                durationTotalLabel: LessonPlayerReady.formatClock(duration),
                durationLabelKey: LessonPlayerReady.formatClock(duration),
              ),
            ),
          );
        }
        return;
      }
    }

    // After settle, ignore sudden glitch drops to ~0 (Bunny race).
    if (!ended &&
        !_userScrubbed &&
        _resumeSettled &&
        _trustedPositionSeconds > 5 &&
        position < 2) {
      debugPrint(
        '[Progress] ignore glitch position=$position '
        '(trusted=$_trustedPositionSeconds)',
      );
      return;
    }

    var nextProgress = duration > 0
        ? (position / duration).clamp(0.0, 1.0)
        : progress.clamp(0.0, 1.0);
    if (ended) nextProgress = 1.0;

    // Completion only from genuine end / threshold — not from page open.
    final reachedComplete =
        ended || nextProgress >= _completionProgress || current.isCompleted;
    if (reachedComplete) {
      nextProgress = 1.0;
    }

    final displayPosition =
        reachedComplete && duration > 0 ? duration : position;

    if (displayPosition > _trustedPositionSeconds) {
      _trustedPositionSeconds = displayPosition;
    } else if (_userScrubbed || reachedComplete) {
      _trustedPositionSeconds = displayPosition;
    }

    final now = DateTime.now();
    final shouldLog = _lastUiLogAt == null ||
        now.difference(_lastUiLogAt!) >= const Duration(milliseconds: 800);
    if (shouldLog) {
      _lastUiLogAt = now;
      debugPrint(
        '[Progress] lessonId=${current.lessonId} '
        'trusted=$_trustedPositionSeconds '
        'ui=$displayPosition '
        'completed=$reachedComplete',
      );
    }

    final nextData = current.data.copyWith(
      progress: nextProgress,
      positionLabel: LessonPlayerReady.formatClock(displayPosition),
      durationTotalLabel: duration > 0
          ? LessonPlayerReady.formatClock(duration)
          : current.data.durationTotalLabel,
      durationLabelKey: duration > 0
          ? LessonPlayerReady.formatClock(duration)
          : current.data.durationLabelKey,
    );

    emit(
      current.copyWith(
        data: nextData,
        playbackProgress: nextProgress,
        positionSeconds: displayPosition,
        durationSeconds: duration > 0 ? duration : current.durationSeconds,
        isCompleted: reachedComplete,
        isPlaying: ended ? false : current.isPlaying,
      ),
    );

    final justCompleted = reachedComplete && !current.isCompleted;
    if (ended || justCompleted) {
      _cancelPausePersistTimer();
      unawaited(
        _persistToBackend(
          force: true,
          completed: true,
          reason: 'end',
        ),
      );
      return;
    }

    final due = _lastProgressReportAt == null ||
        now.difference(_lastProgressReportAt!) >= _persistInterval;
    if (current.isPlaying &&
        due &&
        _resumeSettled &&
        _trustedPositionSeconds > 0) {
      unawaited(
        _persistToBackend(
          force: false,
          completed: false,
          reason: 'periodic',
        ),
      );
    }
  }

  /// User scrub on the progress bar.
  void seekTo(double value) {
    final current = state;
    if (current is! LessonPlayerReady) return;
    _userScrubbed = true;
    _resumeSettled = true;
    final progress = value.clamp(0.0, 1.0);
    final duration = current.durationSeconds;
    final position =
        duration > 0 ? (progress * duration).round() : current.positionSeconds;
    final completed = progress >= _completionProgress || current.isCompleted;
    _trustedPositionSeconds =
        completed && duration > 0 ? duration : position;

    emit(
      current.copyWith(
        playbackProgress: completed ? 1.0 : progress,
        positionSeconds: completed && duration > 0 ? duration : position,
        isCompleted: completed,
        data: current.data.copyWith(
          progress: completed ? 1.0 : progress,
          positionLabel: LessonPlayerReady.formatClock(
            completed && duration > 0 ? duration : position,
          ),
        ),
      ),
    );
    unawaited(
      _persistToBackend(
        force: true,
        completed: completed,
        reason: 'scrub',
      ),
    );
  }

  void skipBySeconds(int seconds) {
    final current = state;
    if (current is! LessonPlayerReady) return;
    final total = current.durationSeconds;
    if (total <= 0) {
      seekTo((current.playbackProgress + (seconds / 600)).clamp(0.0, 1.0));
      return;
    }
    final next = (current.positionSeconds + seconds).clamp(0, total);
    seekTo(next / total);
  }

  /// Persist immediately (exit lesson / background / lesson change).
  Future<void> flushProgress({String reason = 'exit'}) {
    if (reason == 'exit' && _exitFlushDone) {
      return Future<void>.value();
    }
    if (reason == 'exit') _exitFlushDone = true;
    _cancelPausePersistTimer();
    final current = state;
    final completed =
        current is LessonPlayerReady && current.isCompleted;
    return _persistToBackend(
      force: true,
      completed: completed,
      reason: reason,
    );
  }

  void _scheduleSignificantPausePersist({required String reason}) {
    _cancelPausePersistTimer();
    _pausePersistTimer = Timer(_significantPauseDelay, () {
      final current = state;
      if (current is! LessonPlayerReady) return;
      if (current.isPlaying) return;
      if (!_resumeSettled) return;
      if (_trustedPositionSeconds <= 0 && _backendResumeSeconds <= 0) return;
      unawaited(
        _persistToBackend(
          force: true,
          completed: current.isCompleted,
          reason: reason,
        ),
      );
    });
  }

  void _cancelPausePersistTimer() {
    _pausePersistTimer?.cancel();
    _pausePersistTimer = null;
  }

  Future<void> _persistToBackend({
    required bool force,
    required bool completed,
    required String reason,
  }) async {
    final current = state;
    if (current is! LessonPlayerReady) {
      debugPrint('[Progress] SKIP reason=$reason — state not ready');
      return;
    }
    if (current.isFreeTrial || isFreeTrial) {
      debugPrint(
        '[Progress] SKIP reason=$reason — freeTrial=true lessonId=${current.lessonId}',
      );
      return;
    }

    if (!_resumeSettled && !completed && !_userScrubbed) {
      debugPrint(
        '[Progress] SKIP reason=$reason — resume not settled '
        '(backend=$_backendResumeSeconds trusted=$_trustedPositionSeconds)',
      );
      return;
    }

    final duration = current.durationSeconds;
    final position = completed && duration > 0
        ? duration
        : (_trustedPositionSeconds > 0
            ? _trustedPositionSeconds
            : current.positionSeconds);

    // Never POST 0 — pre-seek ticks and accidental scrubs must not reset.
    if (!completed && position <= 0) {
      debugPrint(
        '[Progress] SKIP reason=$reason — refuse to POST 0 '
        '(backend saved $_backendResumeSeconds)',
      );
      return;
    }

    final now = DateTime.now();
    if (!force &&
        _lastProgressReportAt != null &&
        now.difference(_lastProgressReportAt!) < _persistInterval) {
      debugPrint('[Progress] SKIP reason=$reason — throttled 12s');
      return;
    }

    if (!force &&
        _lastPostedPosition >= 0 &&
        (position - _lastPostedPosition).abs() < _minPositionDeltaSeconds &&
        !completed) {
      debugPrint(
        '[Progress] SKIP reason=$reason — no meaningful change '
        '(lastPosted=$_lastPostedPosition position=$position)',
      );
      return;
    }

    if (_reportInFlight) {
      debugPrint('[Progress] QUEUE reason=$reason — in flight');
      if (force) _persistQueued = true;
      return;
    }

    final isCompleted = completed || current.isCompleted;

    debugPrint('[Progress] lessonId=${current.lessonId}');
    debugPrint('[Progress] backend saved position=$_backendResumeSeconds');
    debugPrint('[Progress] Bunny current position=$position');
    debugPrint(
      '[Progress] POST body={isCompleted:$isCompleted,lastPositionSeconds:$position}',
    );

    _reportInFlight = true;
    _lastProgressReportAt = now;
    try {
      await _reportProgress(
        progress: isCompleted ? 1.0 : current.displayProgress,
        isCompleted: isCompleted,
        lastPositionSeconds: position,
        reason: reason,
      );
      _lastPostedPosition = position;
      if (position > _backendResumeSeconds) {
        _backendResumeSeconds = position;
      }
    } finally {
      _reportInFlight = false;
      if (_persistQueued) {
        _persistQueued = false;
        unawaited(
          _persistToBackend(
            force: true,
            completed: isCompleted,
            reason: reason,
          ),
        );
      }
    }
  }

  void setNoteDraft(String value) {
    final current = state;
    if (current is! LessonPlayerReady) return;
    emit(
      current.copyWith(
        noteDraft: value,
        clearNoteFailure: true,
      ),
    );
  }

  void setQuestionDraft(String value) {
    final current = state;
    if (current is! LessonPlayerReady) return;
    emit(
      current.copyWith(
        questionDraft: value,
        clearQuestionFailure: true,
      ),
    );
  }

  Future<void> saveNote() async {
    final current = state;
    if (current is! LessonPlayerReady || !current.canSaveNote) return;

    final content = current.noteDraft.trim();
    if (content.isEmpty || content.length > 1000) return;

    emit(
      current.copyWith(
        isSubmittingNote: true,
        clearNoteFailure: true,
      ),
    );

    final createResult = await _createLessonNoteUseCase(
      lessonId: current.lessonId,
      content: content,
    );

    await createResult.fold(
      onFailure: (failure) async {
        final latest = state;
        if (latest is! LessonPlayerReady) return;
        emit(
          latest.copyWith(
            isSubmittingNote: false,
            noteFailure: failure,
          ),
        );
      },
      onSuccess: (_) async {
        final listResult = await _getLessonNotesUseCase(current.lessonId);
        final latest = state;
        if (latest is! LessonPlayerReady) return;

        listResult.fold(
          onFailure: (failure) {
            emit(
              latest.copyWith(
                isSubmittingNote: false,
                noteDraft: '',
                noteFailure: failure,
              ),
            );
          },
          onSuccess: (notes) {
            emit(
              latest.copyWith(
                isSubmittingNote: false,
                noteDraft: '',
                clearNoteFailure: true,
                data: latest.data.copyWith(
                  notes: [
                    for (final n in notes) LessonToPlayerMapper.mapNote(n),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> sendQuestion() async {
    final current = state;
    if (current is! LessonPlayerReady || !current.canSendQuestion) return;

    final questionText = current.questionDraft.trim();
    if (questionText.isEmpty || questionText.length > 1000) return;

    emit(
      current.copyWith(
        isSubmittingQuestion: true,
        clearQuestionFailure: true,
      ),
    );

    final createResult = await _createLessonQuestionUseCase(
      lessonId: current.lessonId,
      questionText: questionText,
    );

    await createResult.fold(
      onFailure: (failure) async {
        final latest = state;
        if (latest is! LessonPlayerReady) return;
        emit(
          latest.copyWith(
            isSubmittingQuestion: false,
            questionFailure: failure,
          ),
        );
      },
      onSuccess: (_) async {
        final listResult =
            await _getLessonQuestionsUseCase(current.lessonId);
        final latest = state;
        if (latest is! LessonPlayerReady) return;

        listResult.fold(
          onFailure: (failure) {
            emit(
              latest.copyWith(
                isSubmittingQuestion: false,
                questionDraft: '',
                questionFailure: failure,
              ),
            );
          },
          onSuccess: (questions) {
            emit(
              latest.copyWith(
                isSubmittingQuestion: false,
                questionDraft: '',
                clearQuestionFailure: true,
                data: latest.data.copyWith(
                  questions: [
                    for (final q in questions)
                      LessonToPlayerMapper.mapQuestion(q),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _reportProgress({
    required double progress,
    required bool isCompleted,
    required int lastPositionSeconds,
    required String reason,
  }) async {
    final current = state;
    if (current is! LessonPlayerReady) return;
    if (current.isFreeTrial || isFreeTrial) {
      debugPrint('[Progress] _reportProgress blocked freeTrial reason=$reason');
      return;
    }

    final result = await _reportLessonProgressUseCase(
      lessonId: current.lessonId,
      isCompleted: isCompleted,
      lastPositionSeconds: lastPositionSeconds,
    );
    result.fold(
      onFailure: (failure) {
        debugPrint(
          '[Progress] POST status=FAILED reason=$reason '
          'lessonId=${current.lessonId} failure=$failure',
        );
      },
      onSuccess: (_) {
        debugPrint(
          '[Progress] POST status=OK reason=$reason '
          'lessonId=${current.lessonId} '
          'returned isCompleted=$isCompleted '
          'lastPositionSeconds=$lastPositionSeconds',
        );
      },
    );
  }

  @override
  Future<void> close() async {
    // Exit flush is owned by the view dispose / explicit leave handlers.
    _cancelPausePersistTimer();
    return super.close();
  }

  static int _secondsFromLabel(String label) {
    final parts = label.split(':');
    if (parts.length != 2) return 0;
    final minutes = int.tryParse(parts[0]) ?? 0;
    final seconds = int.tryParse(parts[1]) ?? 0;
    return minutes * 60 + seconds;
  }

  static const LessonPlayerData emptyData = LessonPlayerData(
    lessonNumber: 0,
    durationLabelKey: '0:00',
    progress: 0,
    positionLabel: '0:00',
    durationTotalLabel: '0:00',
    thumbnailAsset: AssetsManager.videoThum,
    aboutKey: '',
    attachments: [],
    notes: [],
    questions: [],
  );
}
