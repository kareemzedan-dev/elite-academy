import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_pull_refresh.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/features/support/domain/entities/support_models.dart';
import 'package:elite_academy/features/support/presentation/widgets/support_info_banner.dart';

class LegalDocumentView extends StatelessWidget {
  const LegalDocumentView({
    super.key,
    required this.titleKey,
    required this.bannerTextKey,
    required this.bannerAsset,
    this.sections = const [],
    this.introKey,
    this.content,
    this.onRefresh,
  });

  final String titleKey;
  final String bannerTextKey;
  final String bannerAsset;
  final List<LegalSection> sections;
  final String? introKey;

  /// Raw API body content (HTML/text). When set, shown instead of [sections].
  final String? content;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return FeatureSheetScaffold(
      title: titleKey.tr(),
      backStyle: FeatureBackStyle.navy,
      body: AppPullRefresh(
        onRefresh: onRefresh ?? () async {},
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsetsDirectional.only(
            start: AppSizes.p16,
            end: AppSizes.p16,
            top: AppSizes.h16,
            bottom: AppSizes.h24,
          ),
          children: [
            SupportInfoBanner(
              text: bannerTextKey.tr(),
              illustrationAsset: bannerAsset,
            ),
            SizedBox(height: AppSizes.h16),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'legal_last_update'.tr(),
                    style: StylesManager.subtitleRegular(
                      colors.subtitle,
                    ).copyWith(fontSize: AppSizes.sp13),
                  ),
                  const TextSpan(text: ' '),
                  TextSpan(
                    text: 'legal_last_update_date'.tr(),
                    style:
                        StylesManager.languageLabel(
                          ColorsManager.otpActiveBorder,
                        ).copyWith(
                          fontSize: AppSizes.sp13,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
            ),
            if (introKey != null) ...[
              SizedBox(height: AppSizes.h12),
              Text(
                introKey!.tr(),
                style: StylesManager.subtitleRegular(
                  colors.subtitle,
                ).copyWith(fontSize: AppSizes.sp13, height: 1.55),
              ),
            ],
            SizedBox(height: AppSizes.h20),
            if (content != null && content!.isNotEmpty)
              Text(
                content!,
                style: StylesManager.subtitleRegular(
                  colors.subtitle,
                ).copyWith(fontSize: AppSizes.sp13, height: 1.55),
              )
            else
              for (final section in sections) ...[
                Text(
                  section.titleKey.trOrRaw(),
                  style: StylesManager.languageLabel(colors.onSurface).copyWith(
                    fontSize: AppSizes.sp15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: AppSizes.h8),
                Text(
                  section.bodyKey.trOrRaw(),
                  style: StylesManager.subtitleRegular(
                    colors.subtitle,
                  ).copyWith(fontSize: AppSizes.sp13, height: 1.55),
                ),
                SizedBox(height: AppSizes.h16),
              ],
          ],
        ),
      ),
    );
  }
}
