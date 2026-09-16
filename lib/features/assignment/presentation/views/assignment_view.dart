import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failure_message.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_pull_refresh.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/score_ring.dart';
import 'package:elite_academy/core/widgets/secondary_button.dart';
import 'package:elite_academy/core/widgets/shimmer/shimmer_skeletons.dart';
import 'package:elite_academy/features/assignment/domain/entities/assignment_models.dart';
import 'package:elite_academy/features/assignment/domain/usecases/get_assignment_usecase.dart';
import 'package:elite_academy/features/assignment/domain/usecases/submit_assignment_usecase.dart';
import 'package:elite_academy/features/assignment/presentation/cubits/assignment_cubit.dart';
import 'package:elite_academy/features/assignment/presentation/widgets/assignment_sections.dart';

class AssignmentView extends StatelessWidget {
  const AssignmentView({
    super.key,
    this.assignmentId,
    this.initialStatus = AssignmentStatus.upload,
  });

  static const String routeName = '/assignment';

  final String? assignmentId;
  final AssignmentStatus initialStatus;

  @override
  Widget build(BuildContext context) {
    final id = assignmentId ??
        (ModalRoute.of(context)?.settings.arguments as String?) ??
        '';

    return BlocProvider(
      create: (_) => AssignmentCubit(
        getAssignmentUseCase: context.read<GetAssignmentUseCase>(),
        submitAssignmentUseCase: context.read<SubmitAssignmentUseCase>(),
        assignmentId: id,
      )..load(),
      child: const _AssignmentBody(),
    );
  }
}

class _AssignmentBody extends StatelessWidget {
  const _AssignmentBody();

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<AssignmentCubit>();
    final state = cubit.state;

    if (state.isLoading) {
      return const FeatureSheetScaffold(
        title: '',
        backStyle: FeatureBackStyle.navy,
        body: DetailPageShimmer(),
      );
    }

    if (state.hasError || state.data == null) {
      return FeatureSheetScaffold(
        title: context.tr('assignment_section_title'),
        backStyle: FeatureBackStyle.navy,
        body: AppPullRefresh.fill(
          onRefresh: cubit.refresh,
          child: Center(
          child: Padding(
            padding: EdgeInsets.all(AppSizes.p24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  state.failure != null
                      ? failureMessage(state.failure!)
                      : context.tr('error_unknown'),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: AppSizes.h12),
                TextButton(
                  onPressed: cubit.load,
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
          ),
        ),
      );
    }

    if (state.status == AssignmentStatus.graded) {
      return const _AssignmentGradedBody();
    }

    return FeatureSheetScaffold(
      title: context.displayText(state.data!.sectionTitleKey),
      backStyle: FeatureBackStyle.navy,
      footer: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: AppSizes.p20,
            end: AppSizes.p20,
            bottom: AppSizes.h16,
            top: AppSizes.h8,
          ),
          child: state.status == AssignmentStatus.upload
              ? PrimaryButton(
                  label: context.tr('assignment_submit'),
                  isLoading:
                      state.loadStatus == AssignmentLoadStatus.submitting,
                  onPressed: state.canSubmit ? cubit.submit : null,
                )
              : SecondaryButton(
                  label: context.tr('assignment_replace_file'),
                  onPressed: cubit.startReplace,
                ),
        ),
      ),
      body: AppPullRefresh(
        onRefresh: cubit.refresh,
        child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsetsDirectional.only(
          start: AppSizes.p20,
          end: AppSizes.p20,
          top: AppSizes.h16,
          bottom: AppSizes.h16,
        ),
        children: [
          AssignmentDetailsHeader(data: state.data!),
          if (state.failure != null) ...[
            SizedBox(height: AppSizes.h12),
            Text(
              failureMessage(state.failure!),
              style: StylesManager.subtitleRegular(ColorsManager.error).copyWith(
                fontSize: AppSizes.sp12,
              ),
            ),
          ],
          SizedBox(height: AppSizes.h20),
          if (state.status == AssignmentStatus.upload)
            AssignmentUploadSection(
              file: state.file,
              onPick: cubit.pickFile,
            )
          else
            AssignmentSubmittedSection(
              file: state.file ??
                  const AssignmentFile(name: 'submission'),
              submittedAtLabel: state.data!.submittedAtLabel,
            ),
        ],
      ),
      ),
    );
  }
}

class _AssignmentGradedBody extends StatelessWidget {
  const _AssignmentGradedBody();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final cubit = context.watch<AssignmentCubit>();
    final state = cubit.state;
    final data = state.data!;
    final isRtl = Directionality.of(context) == ui.TextDirection.rtl;
    final notes = data.teacherNotesKey;

    return FeatureSheetScaffold(
      title: context.tr('assignment_result_title'),
      backStyle: FeatureBackStyle.navy,
      footer: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: AppSizes.p20,
            end: AppSizes.p20,
            bottom: AppSizes.h16,
            top: AppSizes.h8,
          ),
          child: PrimaryButton(
            label: context.tr('assignment_back_to_course_home'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ),
      body: AppPullRefresh(
        onRefresh: cubit.refresh,
        child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsetsDirectional.only(
          start: AppSizes.p20,
          end: AppSizes.p20,
          top: AppSizes.h16,
          bottom: AppSizes.h16,
        ),
        children: [
          Center(
            child: Image.asset(
              AssetsManager.assignmentGradedIllustration,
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
                        context.tr('assignment_graded_title'),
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
                          'assignment_graded_body',
                          args: ['${data.scorePercent}'],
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
                  progress: data.scorePercent / 100,
                  label: '${data.scorePercent}%',
                  size: AppSizes.w(64),
                  trackColor: colors.divider,
                  labelColor: ColorsManager.otpActiveBorder,
                ),
              ],
            ),
          ),
          if (notes != null && notes.isNotEmpty) ...[
            SizedBox(height: AppSizes.h14),
            Container(
              width: double.infinity,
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('assignment_teacher_notes_label'),
                    style: StylesManager.subtitleRegular(colors.subtitle)
                        .copyWith(fontSize: AppSizes.sp12),
                  ),
                  SizedBox(height: AppSizes.h8),
                  Text(
                    notes.contains('_') ? context.displayText(notes) : notes,
                    textAlign: isRtl ? TextAlign.right : TextAlign.left,
                    style: StylesManager.subtitleRegular(colors.onSurface)
                        .copyWith(
                      fontSize: AppSizes.sp13,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
      ),
    );
  }
}
