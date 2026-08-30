import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failure_message.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/secondary_button.dart';
import 'package:elite_academy/features/quiz/presentation/cubits/quiz_cubit.dart';
import 'package:elite_academy/features/quiz/presentation/views/quiz_result_view.dart';
import 'package:elite_academy/features/quiz/presentation/widgets/quiz_shared_widgets.dart';

class QuizQuestionView extends StatelessWidget {
  const QuizQuestionView({super.key});

  static const String routeName = '/quiz-question';

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final cubit = context.watch<QuizCubit>();
    final state = cubit.state;
    final question = state.currentQuestion;

    return FeatureSheetScaffold(
      title: context.tr('quiz_short_title'),
      backStyle: FeatureBackStyle.navy,
      onBack: () {
        if (state.canGoPrevious) {
          cubit.previousQuestion();
        } else {
          Navigator.of(context).maybePop();
        }
      },
      footer: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: AppSizes.p16,
            end: AppSizes.p16,
            bottom: AppSizes.h12,
            top: AppSizes.h8,
          ),
          child: Row(
            children: [
              if (state.canGoPrevious) ...[
                Expanded(
                  flex: 2,
                  child: SecondaryButton(
                    label: context.tr('quiz_previous'),
                    onPressed: cubit.previousQuestion,
                  ),
                ),
                SizedBox(width: AppSizes.p10),
              ],
              Expanded(
                flex: 3,
                child: PrimaryButton(
                  label: context.tr(
                    state.isLastQuestion ? 'quiz_finish' : 'quiz_next',
                  ),
                  showForwardIcon: true,
                  onPressed: state.canGoNext && !state.isSubmitting
                      ? () async {
                          if (state.isLastQuestion) {
                            final ok = await cubit.completeQuiz();
                            if (!context.mounted) return;
                            if (!ok) {
                              final failure = cubit.state.submitFailure;
                              if (failure != null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(failureMessage(failure)),
                                  ),
                                );
                              }
                              return;
                            }
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute<void>(
                                builder: (_) => BlocProvider.value(
                                  value: cubit,
                                  child: const QuizResultView(),
                                ),
                              ),
                            );
                          } else {
                            cubit.nextQuestion();
                          }
                        }
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: EdgeInsetsDirectional.only(
          start: AppSizes.p20,
          end: AppSizes.p20,
          top: AppSizes.h20,
          bottom: AppSizes.h16,
        ),
        children: [
          Text(
            context.tr(
              'quiz_question_of',
              args: [
                '${state.currentQuestionNumber}',
                '${state.totalQuestions}',
              ],
            ),
            textAlign: TextAlign.center,
            style: StylesManager.languageLabel(colors.onSurface).copyWith(
              fontSize: AppSizes.sp14,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: AppSizes.h12),
          QuizProgressBar(
            key: ValueKey<double>(state.progress),
            progress: state.progress,
          ),
          SizedBox(height: AppSizes.h24),
          Text(
            context.displayText(question.questionKey),
            style: StylesManager.languageLabel(colors.onSurface).copyWith(
              fontSize: AppSizes.sp16,
              fontWeight: FontWeight.w700,
              height: 1.45,
            ),
          ),
          SizedBox(height: AppSizes.h16),
          for (var i = 0; i < question.optionKeys.length; i++) ...[
            if (i > 0) SizedBox(height: AppSizes.h10),
            QuizOptionTile(
              label: context.displayText(question.optionKeys[i]),
              selected: state.selectedOptionIndex == i,
              onTap: () => cubit.selectOption(i),
            ),
          ],
        ],
      ),
    );
  }
}
