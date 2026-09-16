import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/features/quiz/domain/entities/quiz_data.dart';
import 'package:elite_academy/features/quiz/presentation/cubits/quiz_cubit.dart';
import 'package:elite_academy/features/quiz/presentation/quiz_navigation.dart';

class QuizReviewView extends StatelessWidget {
  const QuizReviewView({super.key});

  static const String routeName = '/quiz-review';

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final cubit = context.watch<QuizCubit>();
    final state = cubit.state;

    return FeatureSheetScaffold(
      title: context.tr('quiz_review_title'),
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
            label: context.tr('quiz_continue_next_lesson'),
            showForwardIcon: true,
            onPressed: () => popQuizToCourse(context, extraPops: 1),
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
          Text(
            context.tr(
              'quiz_review_summary',
              args: ['${state.correctCount}', '${state.totalQuestions}'],
            ),
            style: StylesManager.languageLabel(colors.onSurface).copyWith(
              fontSize: AppSizes.sp15,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: AppSizes.h14),
          for (final item in state.reviews) ...[
            _ReviewCard(item: item),
            SizedBox(height: AppSizes.h10),
          ],
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.item});

  final QuizAnswerReview item;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isCorrect = item.isCorrect;
    final hasCorrectness = item.hasCorrectness;
    final bg = !hasCorrectness
        ? (context.isDarkMode ? colors.surface : ColorsManager.white)
        : isCorrect!
            ? (context.isDarkMode
                ? ColorsManager.success.withValues(alpha: 0.15)
                : const Color(0xFFEAF8F0))
            : (context.isDarkMode
                ? ColorsManager.error.withValues(alpha: 0.15)
                : const Color(0xFFFDECEC));
    final border = !hasCorrectness
        ? colors.divider
        : isCorrect!
            ? ColorsManager.success
            : ColorsManager.error;
    final answerColor = !hasCorrectness
        ? colors.onSurface
        : isCorrect!
            ? ColorsManager.success
            : ColorsManager.error;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSizes.p14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        border: Border.all(color: border.withValues(alpha: 0.55)),
      ),
      child: Stack(
        children: [
          // Status icon stays on the physical top-left (matches reference).
          if (hasCorrectness)
            Positioned(
              top: 0,
              left: 0,
              child: Container(
                width: AppSizes.w(22),
                height: AppSizes.w(22),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: border,
                  shape: BoxShape.circle,
                ),
                child: AppIcon(
                  isCorrect! ? Icons.check_rounded : Icons.close_rounded,
                  size: AppSizes.sp14,
                  color: ColorsManager.white,
                ),
              ),
            ),
          Padding(
            padding: EdgeInsetsDirectional.only(end: AppSizes.p4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: hasCorrectness ? AppSizes.w(28) : 0,
                  ),
                  child: Text(
                    context.tr(
                      'quiz_review_question_label',
                      args: [
                        '${item.questionNumber}',
                        context.displayText(item.questionKey),
                      ],
                    ),
                    style: StylesManager.languageLabel(colors.onSurface)
                        .copyWith(
                      fontSize: AppSizes.sp13,
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    ),
                  ),
                ),
                SizedBox(height: AppSizes.h8),
                Text(
                  context.tr(
                    'quiz_review_your_answer',
                    args: [context.displayText(item.userAnswerKey)],
                  ),
                  style: StylesManager.subtitleRegular(answerColor).copyWith(
                    fontSize: AppSizes.sp12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (hasCorrectness &&
                    isCorrect == false &&
                    item.correctAnswerKey.isNotEmpty) ...[
                  SizedBox(height: AppSizes.h4),
                  Text(
                    context.tr(
                      'quiz_review_correct_answer',
                      args: [context.displayText(item.correctAnswerKey)],
                    ),
                    style: StylesManager.subtitleRegular(colors.onSurface)
                        .copyWith(
                      fontSize: AppSizes.sp12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
