import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_upload_zone.dart';
import 'package:elite_academy/features/assignment/domain/entities/assignment_models.dart';
import 'package:elite_academy/features/assignment/presentation/widgets/assignment_meta_card.dart';
import 'package:elite_academy/features/assignment/presentation/widgets/assignment_submission_card.dart';

class AssignmentDetailsHeader extends StatelessWidget {
  const AssignmentDetailsHeader({super.key, required this.data});

  final AssignmentData data;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.displayText(data.titleKey),
          style: StylesManager.languageLabel(colors.onSurface).copyWith(
            fontSize: AppSizes.sp18,
            fontWeight: FontWeight.w800,
            height: 1.35,
          ),
        ),
        SizedBox(height: AppSizes.h10),
        Text(
          context.displayText(data.bodyKey),
          style: StylesManager.subtitleRegular(colors.subtitle).copyWith(
            fontSize: AppSizes.sp13,
            height: 1.5,
          ),
        ),
        SizedBox(height: AppSizes.h16),
        Row(
          children: [
            Expanded(
              child: AssignmentMetaCard(
                icon: Icons.hourglass_bottom_rounded,
                labelKey: 'assignment_deadline_label',
                value: data.deadline,
              ),
            ),
            SizedBox(width: AppSizes.p10),
            Expanded(
              child: AssignmentMetaCard(
                icon: Icons.percent_rounded,
                labelKey: 'assignment_max_grade_label',
                value: context.tr(
                  'assignment_max_points',
                  args: ['${data.maxPoints}'],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class AssignmentUploadSection extends StatelessWidget {
  const AssignmentUploadSection({
    super.key,
    required this.file,
    required this.onPick,
  });

  final AssignmentFile? file;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return AppUploadZone(
      onTap: onPick,
      hintTitleKey: 'assignment_upload_hint_title',
      hintActionKey: 'assignment_upload_hint_action',
      formatsKey: 'assignment_upload_hint_formats',
      preview: file == null
          ? null
          : Column(
              children: [
                Icon(
                  Icons.insert_drive_file_rounded,
                  size: AppSizes.sp(40),
                  color: ColorsManager.primary,
                ),
                SizedBox(height: AppSizes.h12),
                Text(
                  file!.name,
                  textAlign: TextAlign.center,
                  style: StylesManager.languageLabel(colors.onSurface).copyWith(
                    fontSize: AppSizes.sp14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: AppSizes.h8),
                Text(
                  context.tr('assignment_upload_change'),
                  style: StylesManager.languageLabel(ColorsManager.primary)
                      .copyWith(
                    fontSize: AppSizes.sp13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
    );
  }
}

class AssignmentSubmittedSection extends StatelessWidget {
  const AssignmentSubmittedSection({
    super.key,
    required this.file,
    this.submittedAtLabel,
  });

  final AssignmentFile file;
  final String? submittedAtLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AssignmentSubmissionCard(
          file: file,
          submittedAtLabel: submittedAtLabel,
        ),
        SizedBox(height: AppSizes.h16),
        Text(
          context.tr('assignment_under_review_note'),
          style: StylesManager.subtitleRegular(colors.subtitle).copyWith(
            fontSize: AppSizes.sp13,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
