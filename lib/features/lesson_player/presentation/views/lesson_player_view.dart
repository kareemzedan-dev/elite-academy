import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failure_message.dart';
import 'package:elite_academy/core/widgets/app_error_sheet.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/security/screen_protection_service.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/shimmer/shimmer_skeletons.dart';
import 'package:elite_academy/features/learning/domain/usecases/create_lesson_note_usecase.dart';
import 'package:elite_academy/features/learning/domain/usecases/create_lesson_question_usecase.dart';
import 'package:elite_academy/features/learning/domain/usecases/get_lesson_notes_usecase.dart';
import 'package:elite_academy/features/learning/domain/usecases/get_lesson_questions_usecase.dart';
import 'package:elite_academy/features/learning/domain/usecases/get_lesson_usecase.dart';
import 'package:elite_academy/features/learning/domain/usecases/report_lesson_progress_usecase.dart';
import 'package:elite_academy/features/lesson_player/domain/entities/lesson_player_data.dart';
import 'package:elite_academy/features/lesson_player/domain/entities/lesson_player_nav_target.dart';
import 'package:elite_academy/features/lesson_player/presentation/cubits/lesson_player_cubit.dart';
import 'package:elite_academy/features/lesson_player/presentation/lesson_player_navigation.dart';
import 'package:elite_academy/features/lesson_player/presentation/widgets/lesson_assessment_actions.dart';
import 'package:elite_academy/features/lesson_player/presentation/widgets/lesson_player_nav_bar.dart';
import 'package:elite_academy/features/lesson_player/presentation/widgets/lesson_player_tabs.dart';
import 'package:elite_academy/features/lesson_player/presentation/widgets/lesson_player_tabs_content.dart';
import 'package:elite_academy/features/lesson_player/presentation/widgets/lesson_stats_card.dart';
import 'package:elite_academy/features/lesson_player/presentation/widgets/lesson_video_player.dart';

class LessonPlayerView extends StatelessWidget {
  const LessonPlayerView({
    super.key,
    this.lessonId,
    this.data,
    this.isFreeTrial = false,
    this.playlist = const [],
  });

  static const String routeName = '/lesson-player';

  final String? lessonId;
  final LessonPlayerData? data;
  final bool isFreeTrial;
  final List<LessonPlayerNavTarget> playlist;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = LessonPlayerCubit(
          getLessonUseCase: context.read<GetLessonUseCase>(),
          reportLessonProgressUseCase:
              context.read<ReportLessonProgressUseCase>(),
          getLessonQuestionsUseCase:
              context.read<GetLessonQuestionsUseCase>(),
          createLessonQuestionUseCase:
              context.read<CreateLessonQuestionUseCase>(),
          getLessonNotesUseCase: context.read<GetLessonNotesUseCase>(),
          createLessonNoteUseCase: context.read<CreateLessonNoteUseCase>(),
          lessonId: lessonId ?? '',
          isFreeTrial: isFreeTrial,
          initialData: data,
        );
        cubit.load();
        return cubit;
      },
      child: _LessonPlayerBody(
        playlist: playlist,
        isFreeTrial: isFreeTrial,
      ),
    );
  }
}

class _LessonPlayerBody extends StatefulWidget {
  const _LessonPlayerBody({
    required this.playlist,
    required this.isFreeTrial,
  });

  final List<LessonPlayerNavTarget> playlist;
  final bool isFreeTrial;

  @override
  State<_LessonPlayerBody> createState() => _LessonPlayerBodyState();
}

class _LessonPlayerBodyState extends State<_LessonPlayerBody>
    with WidgetsBindingObserver {
  int _lastCaptureBlockGeneration = 0;
  LessonPlayerCubit? _cubit;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _lastCaptureBlockGeneration =
        ScreenProtectionService.instance.captureBlockGeneration;
    ScreenProtectionService.instance.addListener(_onScreenProtectionChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cubit = context.read<LessonPlayerCubit>();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    ScreenProtectionService.instance.removeListener(_onScreenProtectionChanged);
    unawaited(_cubit?.flushProgress(reason: 'exit') ?? Future<void>.value());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      unawaited(
        _cubit?.flushProgress(reason: 'background') ?? Future<void>.value(),
      );
    }
  }

  void _onScreenProtectionChanged() {
    final generation =
        ScreenProtectionService.instance.captureBlockGeneration;
    if (generation <= _lastCaptureBlockGeneration) return;
    _lastCaptureBlockGeneration = generation;
    if (!mounted) return;
    context.read<LessonPlayerCubit>().pausePlayback();
  }

  Future<void> _openNeighbor({
    required String lessonId,
    required int offset,
  }) async {
    await context.read<LessonPlayerCubit>().flushProgress(reason: 'exit');
    if (!mounted) return;
    final neighbor = lessonPlayerNeighbor(
      playlist: widget.playlist,
      currentId: lessonId,
      offset: offset,
    );
    if (neighbor == null) {
      await Navigator.of(context).maybePop();
      return;
    }

    if (!mounted) return;
    await openLessonPlayerNavTarget(
      context,
      target: neighbor,
      playlist: widget.playlist,
      isFreeTrial: widget.isFreeTrial,
      replace: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    AppSizes.init(context);
    final isDark = context.isDarkMode;
    final pageBg =
        isDark ? ColorsManager.backgroundDark : ColorsManager.background;

    return BlocListener<LessonPlayerCubit, LessonPlayerUiState>(
      listenWhen: (prev, next) {
        if (next is! LessonPlayerReady) return false;
        if (prev is! LessonPlayerReady) {
          return next.questionFailure != null || next.noteFailure != null;
        }
        final questionChanged = prev.questionFailure != next.questionFailure &&
            next.questionFailure != null;
        final noteChanged =
            prev.noteFailure != next.noteFailure && next.noteFailure != null;
        return questionChanged || noteChanged;
      },
      listener: (context, state) {
        if (state is! LessonPlayerReady) return;
        final failure = state.noteFailure ?? state.questionFailure;
        if (failure == null) return;
        showFailurePopup(context, failure);
      },
      child: Scaffold(
        backgroundColor: pageBg,
        body: SafeArea(
          child: BlocBuilder<LessonPlayerCubit, LessonPlayerUiState>(
            buildWhen: (prev, next) {
              if (prev.runtimeType != next.runtimeType) return true;
              if (prev is LessonPlayerReady && next is LessonPlayerReady) {
                return prev.lessonId != next.lessonId;
              }
              return true;
            },
            builder: (context, state) {
              return switch (state) {
                LessonPlayerLoading() => const DetailPageShimmer(),
                LessonPlayerError(:final failure) => Center(
                    child: TextButton.icon(
                      onPressed: context.read<LessonPlayerCubit>().load,
                      icon: const Icon(Icons.refresh),
                      label: Text(failureMessage(failure)),
                    ),
                  ),
                LessonPlayerReady() => _LessonPlayerReadyBody(
                    onOpenNeighbor: _openNeighbor,
                  ),
              };
            },
          ),
        ),
      ),
    );
  }
}

class _LessonPlayerReadyBody extends StatelessWidget {
  const _LessonPlayerReadyBody({required this.onOpenNeighbor});

  final Future<void> Function({required String lessonId, required int offset})
      onOpenNeighbor;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsetsDirectional.only(
              start: AppSizes.p16,
              end: AppSizes.p16,
              top: AppSizes.h8,
              bottom: AppSizes.h16,
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _LessonVideoSection(),
                _LessonMetaSection(),
                _LessonTabsSection(),
              ],
            ),
          ),
        ),
        ColoredBox(
          color: colors.sheet,
          child: BlocSelector<LessonPlayerCubit, LessonPlayerUiState, String?>(
            selector: (state) =>
                state is LessonPlayerReady ? state.lessonId : null,
            builder: (context, lessonId) {
              return LessonPlayerNavBar(
                onNext: () {
                  if (lessonId == null) return;
                  onOpenNeighbor(lessonId: lessonId, offset: 1);
                },
                onPrevious: () {
                  if (lessonId == null) return;
                  onOpenNeighbor(lessonId: lessonId, offset: -1);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _LessonVideoSection extends StatelessWidget {
  const _LessonVideoSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LessonPlayerCubit, LessonPlayerUiState>(
      buildWhen: (prev, next) {
        if (prev is! LessonPlayerReady || next is! LessonPlayerReady) {
          return prev.runtimeType != next.runtimeType;
        }
        return prev.data.playback != next.data.playback ||
            prev.data.videoUrl != next.data.videoUrl ||
            prev.data.thumbnailAsset != next.data.thumbnailAsset ||
            prev.isPlaying != next.isPlaying ||
            prev.playbackProgress != next.playbackProgress ||
            prev.positionSeconds != next.positionSeconds ||
            prev.durationSeconds != next.durationSeconds ||
            prev.isCompleted != next.isCompleted;
      },
      builder: (context, state) {
        if (state is! LessonPlayerReady) return const SizedBox.shrink();
        final cubit = context.read<LessonPlayerCubit>();
        return LessonVideoPlayer(
          thumbnailAsset: state.data.thumbnailAsset,
          playback: state.data.playback,
          videoUrl: state.data.videoUrl,
          titleHint: state.data.aboutKey,
          isPlaying: state.isPlaying,
          progress: state.displayProgress,
          positionLabel: state.positionLabel,
          durationLabel: state.durationLabel,
          startSeconds: state.resumeStartSeconds,
          onBack: () {
            cubit.flushProgress(reason: 'exit');
            Navigator.of(context).maybePop();
          },
          onTogglePlay: cubit.togglePlay,
          onSeek: cubit.seekTo,
          onSkipBack: () => cubit.skipBySeconds(-15),
          onSkipForward: () => cubit.skipBySeconds(15),
          onPlaybackProgress: ({
            required double currentTimeSeconds,
            required double durationSeconds,
            required double progress,
            bool ended = false,
          }) {
            cubit.onPlaybackProgress(
              currentTimeSeconds: currentTimeSeconds,
              durationSeconds: durationSeconds,
              progress: progress,
              ended: ended,
            );
          },
          onPlaybackPlay: cubit.onPlaybackPlay,
          onPlaybackPause: cubit.onPlaybackPause,
          onFlushProgress: () => cubit.flushProgress(reason: 'exit'),
        );
      },
    );
  }
}

class _LessonMetaSection extends StatelessWidget {
  const _LessonMetaSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LessonPlayerCubit, LessonPlayerUiState>(
      buildWhen: (prev, next) {
        if (prev is! LessonPlayerReady || next is! LessonPlayerReady) {
          return prev.runtimeType != next.runtimeType;
        }
        return prev.data != next.data ||
            prev.playbackProgress != next.playbackProgress ||
            prev.positionSeconds != next.positionSeconds ||
            prev.durationSeconds != next.durationSeconds ||
            prev.isCompleted != next.isCompleted;
      },
      builder: (context, state) {
        if (state is! LessonPlayerReady) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: AppSizes.h14),
            LessonStatsCard(
              data: state.data.copyWith(
                progress: state.displayProgress,
                durationLabelKey: state.durationLabel,
                durationTotalLabel: state.durationLabel,
                positionLabel: state.positionLabel,
              ),
            ),
            if (lessonQuizNavTarget(state.data) != null ||
                lessonAssignmentNavTarget(state.data) != null) ...[
              SizedBox(height: AppSizes.h14),
              LessonAssessmentActions(data: state.data),
            ],
          ],
        );
      },
    );
  }
}

class _LessonTabsSection extends StatelessWidget {
  const _LessonTabsSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: AppSizes.h14),
        BlocSelector<LessonPlayerCubit, LessonPlayerUiState, LessonPlayerTab?>(
          selector: (state) =>
              state is LessonPlayerReady ? state.tab : null,
          builder: (context, tab) {
            if (tab == null) return const SizedBox.shrink();
            return LessonPlayerTabs(
              selected: tab,
              onChanged: context.read<LessonPlayerCubit>().selectTab,
            );
          },
        ),
        SizedBox(height: AppSizes.h16),
        BlocBuilder<LessonPlayerCubit, LessonPlayerUiState>(
          buildWhen: (prev, next) {
            if (prev is! LessonPlayerReady || next is! LessonPlayerReady) {
              return prev.runtimeType != next.runtimeType;
            }
            return prev.tab != next.tab ||
                prev.data.questions != next.data.questions ||
                prev.data.notes != next.data.notes ||
                prev.data.aboutKey != next.data.aboutKey ||
                prev.data.attachments != next.data.attachments ||
                prev.isSubmittingNote != next.isSubmittingNote ||
                prev.isSubmittingQuestion != next.isSubmittingQuestion;
          },
          builder: (context, state) {
            if (state is! LessonPlayerReady) return const SizedBox.shrink();
            final cubit = context.read<LessonPlayerCubit>();
            return switch (state.tab) {
              LessonPlayerTab.about => LessonAboutTab(
                  aboutKey: state.data.aboutKey,
                ),
              LessonPlayerTab.attachments => LessonAttachmentsTab(
                  attachments: state.data.attachments,
                ),
              LessonPlayerTab.notes => LessonNotesTab(
                  key: const ValueKey('lesson-notes-tab'),
                  notes: state.notes,
                  onSave: cubit.saveNote,
                  enabled: !state.isSubmittingNote,
                ),
              LessonPlayerTab.qa => LessonQaTab(
                  key: const ValueKey('lesson-qa-tab'),
                  questions: state.data.questions,
                  onSend: cubit.sendQuestion,
                  enabled: !state.isSubmittingQuestion,
                ),
            };
          },
        ),
      ],
    );
  }
}
