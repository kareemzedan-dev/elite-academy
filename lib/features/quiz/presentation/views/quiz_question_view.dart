import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/secondary_button.dart';
import 'package:elite_academy/features/quiz/presentation/view_models/quiz_view_model.dart';
import 'package:elite_academy/features/quiz/presentation/views/quiz_result_view.dart';
import 'package:elite_academy/features/quiz/presentation/widgets/quiz_shared_widgets.dart';

class QuizQuestionView extends StatelessWidget {
  const QuizQuestionView({super.key});

  static const String routeName = '/quiz-question';

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final vm = context.watch<QuizViewModel>();
    final question = vm.currentQuestion;

    return FeatureSheetScaffold(
      title: context.tr('quiz_short_title'),
      backStyle: FeatureBackStyle.navy,
      onBack: () {
        if (vm.canGoPrevious) {
          vm.previousQuestion();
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
              if (vm.canGoPrevious) ...[
                Expanded(
                  flex: 2,
                  child: SecondaryButton(
                    label: context.tr('quiz_previous'),
                    onPressed: vm.previousQuestion,
                  ),
                ),
                SizedBox(width: AppSizes.p10),
              ],
              Expanded(
                flex: 3,
                child: PrimaryButton(
                  label: context.tr(
                    vm.isLastQuestion ? 'quiz_finish' : 'quiz_next',
                  ),
                  showForwardIcon: true,
                  onPressed: vm.canGoNext
                      ? () {
                          if (vm.isLastQuestion) {
                            vm.completeQuiz();
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute<void>(
                                builder: (_) => ChangeNotifierProvider.value(
                                  value: vm,
                                  child: const QuizResultView(),
                                ),
                              ),
                            );
                          } else {
                            vm.nextQuestion();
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
                '${vm.currentQuestionNumber}',
                '${vm.totalQuestions}',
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
            key: ValueKey<double>(vm.progress),
            progress: vm.progress,
          ),
          SizedBox(height: AppSizes.h24),
          Text(
            context.tr(question.questionKey),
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
              label: context.tr(question.optionKeys[i]),
              selected: vm.selectedOptionIndex == i,
              onTap: () => vm.selectOption(i),
            ),
          ],
        ],
      ),
    );
  }
}
