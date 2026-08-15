import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/features/lesson_player/domain/entities/lesson_player_data.dart';
import 'package:elite_academy/features/lesson_player/presentation/view_models/lesson_player_view_model.dart';
import 'package:elite_academy/features/lesson_player/presentation/widgets/lesson_player_nav_bar.dart';
import 'package:elite_academy/features/lesson_player/presentation/widgets/lesson_player_tabs.dart';
import 'package:elite_academy/features/lesson_player/presentation/widgets/lesson_player_tabs_content.dart';
import 'package:elite_academy/features/lesson_player/presentation/widgets/lesson_stats_card.dart';
import 'package:elite_academy/features/lesson_player/presentation/widgets/lesson_video_player.dart';

class LessonPlayerView extends StatelessWidget {
  const LessonPlayerView({super.key, this.data});

  static const String routeName = '/lesson-player';

  final LessonPlayerData? data;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LessonPlayerViewModel(data: data),
      child: const _LessonPlayerBody(),
    );
  }
}

class _LessonPlayerBody extends StatelessWidget {
  const _LessonPlayerBody();

  @override
  Widget build(BuildContext context) {
    AppSizes.init(context);
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final vm = context.watch<LessonPlayerViewModel>();
    final pageBg =
        isDark ? ColorsManager.backgroundDark : ColorsManager.background;

    return Scaffold(
      backgroundColor: pageBg,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsetsDirectional.only(
                  start: AppSizes.p16,
                  end: AppSizes.p16,
                  top: AppSizes.h8,
                  bottom: AppSizes.h16,
                ),
                children: [
                  LessonVideoPlayer(
                    thumbnailAsset: vm.data.thumbnailAsset,
                    isPlaying: vm.isPlaying,
                    progress: vm.playbackProgress,
                    positionLabel: vm.data.positionLabel,
                    durationLabel: vm.data.durationTotalLabel,
                    onBack: () => Navigator.of(context).maybePop(),
                    onTogglePlay: vm.togglePlay,
                    onSeek: vm.seekTo,
                    onSkipBack: () => vm.skipBySeconds(-15),
                    onSkipForward: () => vm.skipBySeconds(15),
                  ),
                  SizedBox(height: AppSizes.h14),
                  LessonStatsCard(data: vm.data),
                  SizedBox(height: AppSizes.h14),
                  LessonPlayerTabs(
                    selected: vm.tab,
                    onChanged: vm.selectTab,
                  ),
                  SizedBox(height: AppSizes.h16),
                  switch (vm.tab) {
                    LessonPlayerTab.about => LessonAboutTab(
                        aboutKey: vm.data.aboutKey,
                      ),
                    LessonPlayerTab.attachments => LessonAttachmentsTab(
                        attachments: vm.data.attachments,
                      ),
                    LessonPlayerTab.notes => LessonNotesTab(
                        notes: vm.notes,
                        draft: vm.noteDraft,
                        onDraftChanged: vm.setNoteDraft,
                        onSave: vm.saveNote,
                        canSave: vm.canSaveNote,
                      ),
                    LessonPlayerTab.qa => LessonQaTab(
                        questions: vm.data.questions,
                        draft: vm.questionDraft,
                        onDraftChanged: vm.setQuestionDraft,
                        onSend: vm.clearQuestionDraft,
                        canSend: vm.canSendQuestion,
                      ),
                  },
                ],
              ),
            ),
            ColoredBox(
              color: colors.sheet,
              child: LessonPlayerNavBar(
                onNext: () {},
                onPrevious: () => Navigator.of(context).maybePop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
