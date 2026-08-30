import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/score_ring.dart';
import 'package:elite_academy/core/widgets/secondary_button.dart';
import 'package:elite_academy/features/quiz/presentation/cubits/quiz_cubit.dart';
import 'package:elite_academy/features/quiz/presentation/views/course_completion_view.dart';
import 'package:elite_academy/features/quiz/presentation/views/quiz_review_view.dart';
import 'package:elite_academy/features/quiz/presentation/widgets/quiz_shared_widgets.dart';

class QuizResultView extends StatelessWidget {
  const QuizResultView({super.key});

  static const String routeName = '/quiz-result';

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final cubit = context.watch<QuizCubit>();
    final state = cubit.state;

    return FeatureSheetScaffold(
      title: context.tr('quiz_result_title'),
      backStyle: FeatureBackStyle.navy,
      footer: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: AppSizes.p16,
            end: AppSizes.p16,
            bottom: AppSizes.h12,
            top: AppSizes.h8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SecondaryButton(
                label: context.tr('quiz_review_answers'),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => BlocProvider.value(
                        value: cubit,
                        child: const QuizReviewView(),
                      ),
                    ),
                  );
                },
              ),
              SizedBox(height: AppSizes.h10),
              PrimaryButton(
                label: context.tr('quiz_continue_next_lesson'),
                showForwardIcon: true,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CourseCompletionView(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: EdgeInsetsDirectional.only(
          start: AppSizes.p16,
          end: AppSizes.p16,
          top: AppSizes.h16,
          bottom: AppSizes.h16,
        ),
        children: [
          Center(
            child: Image.asset(
              AssetsManager.quizResultIllustration,
              height: AppSizes.h(150),
              fit: BoxFit.contain,
              matchTextDirection: false,
            ),
          ),
          SizedBox(height: AppSizes.h16),
          Container(
            padding: EdgeInsets.all(AppSizes.p14),
            decoration: BoxDecoration(
              color: isDark ? colors.surface : ColorsManager.white,
              borderRadius: BorderRadius.circular(AppSizes.r16),
              boxShadow: [
                BoxShadow(
                  color: ColorsManager.black.withValues(alpha: 0.05),
                  blurRadius: AppSizes.w(10),
                  offset: Offset(0, AppSizes.h(2)),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr(
                          state.passed
                              ? 'quiz_passed_title'
                              : 'quiz_failed_title',
                        ),
                        style: StylesManager.languageLabel(colors.onSurface)
                            .copyWith(
                          fontSize: AppSizes.sp14,
                          fontWeight: FontWeight.w800,
                          height: 1.35,
                        ),
                      ),
                      SizedBox(height: AppSizes.h8),
                      Text(
                        context.tr(
                          state.passed
                              ? 'quiz_passed_body'
                              : 'quiz_failed_body',
                          args: [
                            '${state.scorePercent}',
                            '${state.data.passingScorePercent}',
                          ],
                        ),
                        style: StylesManager.subtitleRegular(colors.subtitle)
                            .copyWith(
                          fontSize: AppSizes.sp12,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: AppSizes.p12),
                ScoreRing(
                  progress: state.scorePercent / 100,
                  label: '${state.scorePercent}%',
                  size: AppSizes.w(64),
                  trackColor: colors.divider,
                  labelColor: colors.onSurface,
                ),
              ],
            ),
          ),
          SizedBox(height: AppSizes.h14),
          Row(
            children: [
              Expanded(
                child: QuizStatCard(
                  icon: Icons.check_rounded,
                  iconBg: const Color(0xFFE8F8EF),
                  iconColor: ColorsManager.success,
                  labelKey: 'quiz_stat_correct',
                  value: '${state.correctCount} / ${state.totalQuestions}',
                ),
              ),
              SizedBox(width: AppSizes.p8),
              Expanded(
                child: QuizStatCard(
                  icon: Icons.close_rounded,
                  iconBg: const Color(0xFFFDECEC),
                  iconColor: ColorsManager.error,
                  labelKey: 'quiz_stat_incorrect',
                  value: '${state.incorrectCount} / ${state.totalQuestions}',
                ),
              ),
              SizedBox(width: AppSizes.p8),
              Expanded(
                child: QuizStatCard(
                  icon: Icons.hourglass_bottom_rounded,
                  iconBg: const Color(0xFFFFF1E6),
                  iconColor: const Color(0xFFE8A05A),
                  labelKey: 'quiz_stat_time',
                  value: context.tr(state.timeSpentKey),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
