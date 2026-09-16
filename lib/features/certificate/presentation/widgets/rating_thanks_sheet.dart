import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/sheet_drag_handle.dart';
import 'package:elite_academy/features/certificate/presentation/views/certificate_view.dart';

/// Shown after a course rating is submitted.
class RatingThanksSheet extends StatelessWidget {
  const RatingThanksSheet({super.key, this.courseId, this.courseTitle});

  final String? courseId;
  final String? courseTitle;

  static Future<void> show(
    BuildContext context, {
    String? courseId,
    String? courseTitle,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ColorsManager.transparent,
      builder: (_) =>
          RatingThanksSheet(courseId: courseId, courseTitle: courseTitle),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      width: double.infinity,
      padding: EdgeInsetsDirectional.only(
        start: AppSizes.p24,
        end: AppSizes.p24,
        top: AppSizes.p12,
        bottom: AppSizes.h24,
      ),
      decoration: BoxDecoration(
        color: colors.sheet,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.r32)),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.black.withValues(alpha: 0.08),
            blurRadius: AppSizes.w(24),
            offset: Offset(0, -AppSizes.h(4)),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetDragHandle(),
            SizedBox(height: AppSizes.h20),
            Image.asset(
              AssetsManager.ratingThanksIllustration,
              height: AppSizes.h(160),
              fit: BoxFit.contain,
              matchTextDirection: false,
            ),
            SizedBox(height: AppSizes.h20),
            Text(
              context.tr('rating_thanks_title'),
              textAlign: TextAlign.center,
              style: StylesManager.languageLabel(
                colors.onSurface,
              ).copyWith(fontSize: AppSizes.sp20, fontWeight: FontWeight.w800),
            ),
            SizedBox(height: AppSizes.h10),
            Text(
              context.tr('rating_thanks_body'),
              textAlign: TextAlign.center,
              style: StylesManager.subtitleRegular(
                colors.subtitle,
              ).copyWith(fontSize: AppSizes.sp13, height: 1.5),
            ),
            SizedBox(height: AppSizes.h28),
            Builder(
              builder: (context) {
                final isRtl =
                    Directionality.of(context) == ui.TextDirection.rtl;
                final playChip = Container(
                  width: AppSizes.w(28),
                  height: AppSizes.w(28),
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: ColorsManager.white,
                    shape: BoxShape.circle,
                  ),
                  child: AppAssetIcon(
                    AssetsManager.playFillMingcute,
                    size: AppSizes.sp14,
                    color: ColorsManager.primary,
                  ),
                );
                return PrimaryButton(
                  label: context.tr('course_completion_view_certificate'),
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => CertificateView(
                          courseId: courseId,
                          courseTitle: courseTitle,
                        ),
                      ),
                    );
                  },
                  // Keep play chip on the physical left (per screenshot).
                  leading: isRtl ? null : playChip,
                  trailing: isRtl ? playChip : null,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
