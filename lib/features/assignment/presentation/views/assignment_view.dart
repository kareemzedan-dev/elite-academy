import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/score_ring.dart';
import 'package:elite_academy/core/widgets/secondary_button.dart';
import 'package:elite_academy/features/assignment/domain/assignment_demo_data.dart';
import 'package:elite_academy/features/assignment/presentation/view_models/assignment_view_model.dart';
import 'package:elite_academy/features/assignment/presentation/widgets/assignment_sections.dart';

class AssignmentView extends StatelessWidget {
  const AssignmentView({
    super.key,
    this.initialStatus = AssignmentStatus.upload,
  });

  static const String routeName = '/assignment';

  final AssignmentStatus initialStatus;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AssignmentViewModel(
        data: AssignmentDemoData.demo,
        initialStatus: initialStatus,
        initialFile: initialStatus == AssignmentStatus.upload
            ? null
            : const AssignmentFile(name: 'حل_التمارين.pdf'),
      ),
      child: const _AssignmentBody(),
    );
  }
}

class _AssignmentBody extends StatelessWidget {
  const _AssignmentBody();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AssignmentViewModel>();

    if (vm.status == AssignmentStatus.graded) {
      return const _AssignmentGradedBody();
    }

    return FeatureSheetScaffold(
      title: context.tr(vm.data.sectionTitleKey),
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
          child: vm.status == AssignmentStatus.upload
              ? PrimaryButton(
                  label: context.tr('assignment_submit'),
                  onPressed: vm.canSubmit ? vm.submit : null,
                )
              : SecondaryButton(
                  label: context.tr('assignment_replace_file'),
                  onPressed: vm.startReplace,
                ),
        ),
      ),
      body: ListView(
        padding: EdgeInsetsDirectional.only(
          start: AppSizes.p20,
          end: AppSizes.p20,
          top: AppSizes.h16,
          bottom: AppSizes.h16,
        ),
        children: [
          AssignmentDetailsHeader(data: vm.data),
          SizedBox(height: AppSizes.h20),
          if (vm.status == AssignmentStatus.upload)
            AssignmentUploadSection(
              file: vm.file,
              onPick: vm.pickDemoFile,
            )
          else if (vm.file != null)
            AssignmentSubmittedSection(
              file: vm.file!,
              onOpenResult: vm.openGradedResult,
            ),
        ],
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
    final vm = context.watch<AssignmentViewModel>();
    final isRtl = Directionality.of(context) == ui.TextDirection.rtl;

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
      body: ListView(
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
                          args: [
                            '${vm.data.scorePercent}',
                            '${vm.data.passingPercent}',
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
                  progress: vm.data.scorePercent / 100,
                  label: '${vm.data.scorePercent}%',
                  size: AppSizes.w(64),
                  trackColor: colors.divider,
                  labelColor: ColorsManager.otpActiveBorder,
                ),
              ],
            ),
          ),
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
                  context.tr(vm.data.teacherNotesKey!),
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
      ),
    );
  }
}
