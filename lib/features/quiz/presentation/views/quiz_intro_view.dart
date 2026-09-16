import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failure_message.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/shimmer/shimmer_skeletons.dart';
import 'package:elite_academy/features/quiz/domain/entities/quiz_data.dart';
import 'package:elite_academy/features/quiz/domain/usecases/get_quiz_attempt_usecase.dart';
import 'package:elite_academy/features/quiz/domain/usecases/get_quiz_usecase.dart';
import 'package:elite_academy/features/quiz/domain/usecases/submit_quiz_attempt_usecase.dart';
import 'package:elite_academy/features/quiz/presentation/cubits/quiz_cubit.dart';
import 'package:elite_academy/features/quiz/presentation/views/quiz_question_view.dart';
import 'package:elite_academy/features/quiz/presentation/views/quiz_result_view.dart';
import 'package:elite_academy/features/quiz/presentation/widgets/quiz_shared_widgets.dart';

class QuizIntroView extends StatelessWidget {
  const QuizIntroView({
    super.key,
    required this.quizId,
    this.data,
    this.courseId,
    this.courseTitle,
  });

  static const String routeName = '/quiz-intro';

  final String quizId;
  final QuizData? data;
  final String? courseId;
  final String? courseTitle;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = QuizCubit(
          getQuizUseCase: context.read<GetQuizUseCase>(),
          submitQuizAttemptUseCase: context.read<SubmitQuizAttemptUseCase>(),
          getQuizAttemptUseCase: context.read<GetQuizAttemptUseCase>(),
          quizId: quizId,
          data: data,
          courseId: courseId,
          courseTitle: courseTitle,
        );
        if (data == null) {
          cubit.load();
        }
        return cubit;
      },
      child: const _QuizIntroBody(),
    );
  }
}

class _QuizIntroBody extends StatelessWidget {
  const _QuizIntroBody();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final cubit = context.watch<QuizCubit>();
    final state = cubit.state;
    final quiz = state.data;

    return FeatureSheetScaffold(
      title: context.tr('quiz_short_title'),
      backStyle: FeatureBackStyle.navy,
      footer: state.isLoading || state.loadFailure != null
          ? null
          : SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: AppSizes.p16,
                  end: AppSizes.p16,
                  bottom: AppSizes.h12,
                  top: AppSizes.h8,
                ),
                child: PrimaryButton(
                  label: context.tr(
                    state.attempt == null
                        ? 'quiz_start'
                        : (state.passed ? 'quiz_view_result' : 'quiz_retry'),
                  ),
                  showForwardIcon: true,
                  onPressed: () {
                    if (state.attempt != null && state.passed) {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => BlocProvider.value(
                            value: cubit,
                            child: const QuizResultView(),
                          ),
                        ),
                      );
                      return;
                    }
                    cubit.startQuiz();
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => BlocProvider.value(
                          value: cubit,
                          child: const QuizQuestionView(),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
      body: state.isLoading
          ? const DetailPageShimmer()
          : state.loadFailure != null
              ? Center(
                  child: TextButton.icon(
                    onPressed: cubit.load,
                    icon: const Icon(Icons.refresh),
                    label: Text(failureMessage(state.loadFailure!)),
                  ),
                )
              : ListView(
                  padding: EdgeInsetsDirectional.only(
                    start: AppSizes.p20,
                    end: AppSizes.p20,
                    top: AppSizes.h24,
                    bottom: AppSizes.h16,
                  ),
                  children: [
                    Center(
                      child: Image.asset(
                        AssetsManager.quizIntroIllustration,
                        height: AppSizes.h(180),
                        fit: BoxFit.contain,
                        matchTextDirection: false,
                      ),
                    ),
                    SizedBox(height: AppSizes.h20),
                    Text(
                      context.displayText(quiz.titleKey),
                      textAlign: TextAlign.center,
                      style:
                          StylesManager.languageLabel(colors.onSurface).copyWith(
                        fontSize: AppSizes.sp18,
                        fontWeight: FontWeight.w800,
                        height: 1.35,
                      ),
                    ),
                    SizedBox(height: AppSizes.h16),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: AppSizes.p8,
                      runSpacing: AppSizes.p8,
                      children: [
                        QuizInfoChip(
                          label: context.tr(
                            'quiz_questions_count',
                            args: ['${quiz.questionCount}'],
                          ),
                        ),
                        QuizInfoChip(
                          label: context.tr(
                            'quiz_duration_minutes',
                            args: ['${quiz.durationMinutes}'],
                          ),
                        ),
                        QuizInfoChip(
                          label: context.tr(
                            'quiz_passing_score',
                            args: ['${quiz.passingScorePercent}'],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: AppSizes.h16),
                    if (state.attempt != null) ...[
                      Text(
                        context.tr(
                          state.passed
                              ? 'quiz_passed_title'
                              : 'quiz_failed_title',
                        ),
                        textAlign: TextAlign.center,
                        style: StylesManager.languageLabel(colors.onSurface)
                            .copyWith(
                          fontSize: AppSizes.sp14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: AppSizes.h8),
                      Text(
                        context.tr(
                          'quiz_last_score',
                          args: ['${state.scorePercent}'],
                        ),
                        textAlign: TextAlign.center,
                        style: StylesManager.subtitleRegular(colors.subtitle)
                            .copyWith(fontSize: AppSizes.sp12),
                      ),
                      SizedBox(height: AppSizes.h16),
                    ],
                    if (state.attempt == null || !state.passed)
                      Text(
                        context.displayText(quiz.retryNoteKey),
                        textAlign: TextAlign.center,
                        style:
                            StylesManager.subtitleRegular(colors.subtitle).copyWith(
                          fontSize: AppSizes.sp12,
                          height: 1.45,
                        ),
                      ),
                  ],
                ),
    );
  }
}
