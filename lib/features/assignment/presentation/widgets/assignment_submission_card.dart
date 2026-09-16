import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/features/assignment/domain/entities/assignment_models.dart';

class AssignmentSubmissionCard extends StatelessWidget {
  const AssignmentSubmissionCard({
    super.key,
    required this.file,
    this.onTap,
    this.submittedAtLabel,
  });

  final AssignmentFile file;
  final VoidCallback? onTap;
  final String? submittedAtLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Material(
      color: ColorsManager.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        child: Ink(
          padding: EdgeInsets.all(AppSizes.p14),
          decoration: BoxDecoration(
            color: isDark ? colors.surface : ColorsManager.white,
            borderRadius: BorderRadius.circular(AppSizes.r16),
            boxShadow: [
              BoxShadow(
                color: ColorsManager.black.withValues(alpha: 0.06),
                blurRadius: AppSizes.w(12),
                offset: Offset(0, AppSizes.h(3)),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: AppSizes.w(44),
                    height: AppSizes.w(44),
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: ColorsManager.primary,
                      shape: BoxShape.circle,
                    ),
                    child: AppAssetIcon(
                      AssetsManager.documentIcon,
                      size: AppSizes.sp22,
                      color: ColorsManager.white,
                    ),
                  ),
                  SizedBox(width: AppSizes.p12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          file.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: StylesManager.languageLabel(colors.onSurface)
                              .copyWith(
                            fontSize: AppSizes.sp14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: AppSizes.h4),
                        Text(
                          submittedAtLabel == null || submittedAtLabel!.isEmpty
                              ? context.tr('assignment_submitted')
                              : context.tr(
                                  'assignment_submitted_on',
                                  args: [submittedAtLabel!],
                                ),
                          style: StylesManager.subtitleRegular(colors.subtitle)
                              .copyWith(fontSize: AppSizes.sp12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSizes.h12),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSizes.p10,
                  vertical: AppSizes.h6,
                ),
                decoration: BoxDecoration(
                  color: ColorsManager.otpActiveFill,
                  borderRadius: BorderRadius.circular(AppSizes.rFull),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: AppSizes.w(6),
                      height: AppSizes.w(6),
                      decoration: const BoxDecoration(
                        color: ColorsManager.otpActiveBorder,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: AppSizes.p6),
                    Text(
                      context.tr('assignment_status_under_review'),
                      style: StylesManager.languageLabel(
                        ColorsManager.otpActiveBorder,
                      ).copyWith(
                        fontSize: AppSizes.sp11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
