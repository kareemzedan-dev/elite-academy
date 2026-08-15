import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/features/quiz/domain/entities/quiz_data.dart';
import 'package:elite_academy/features/quiz/presentation/view_models/quiz_view_model.dart';
import 'package:elite_academy/features/quiz/presentation/views/quiz_question_view.dart';
import 'package:elite_academy/features/quiz/presentation/widgets/quiz_shared_widgets.dart';

class QuizIntroView extends StatelessWidget {
  const QuizIntroView({super.key, this.data});

  static const String routeName = '/quiz-intro';

  final QuizData? data;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => QuizViewModel(data: data),
      child: const _QuizIntroBody(),
    );
  }
}

class _QuizIntroBody extends StatelessWidget {
  const _QuizIntroBody();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final vm = context.watch<QuizViewModel>();
    final quiz = vm.data;

    return FeatureSheetScaffold(
      title: context.tr('quiz_short_title'),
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
          child: PrimaryButton(
            label: context.tr('quiz_start'),
            showForwardIcon: true,
            onPressed: () {
              vm.startQuiz();
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ChangeNotifierProvider.value(
                    value: vm,
                    child: const QuizQuestionView(),
                  ),
                ),
              );
            },
          ),
        ),
      ),
      body: ListView(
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
            context.tr(quiz.titleKey),
            textAlign: TextAlign.center,
            style: StylesManager.languageLabel(colors.onSurface).copyWith(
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
          Text(
            context.tr(quiz.retryNoteKey),
            textAlign: TextAlign.center,
            style: StylesManager.subtitleRegular(colors.subtitle).copyWith(
              fontSize: AppSizes.sp12,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
