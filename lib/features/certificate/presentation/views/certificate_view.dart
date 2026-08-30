import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_share.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/secondary_button.dart';
import 'package:elite_academy/features/certificate/presentation/cubits/certificate_cubit.dart';

class CertificateView extends StatelessWidget {
  const CertificateView({super.key});

  static const String routeName = '/certificate';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CertificateCubit(),
      child: const _CertificateBody(),
    );
  }
}

class _CertificateBody extends StatelessWidget {
  const _CertificateBody();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final cubit = context.watch<CertificateCubit>();
    final state = cubit.state;

    return FeatureSheetScaffold(
      title: context.tr('certificate_title'),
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Builder(
                builder: (context) {
                  final isRtl =
                      Directionality.of(context) == ui.TextDirection.rtl;
                  final downloadIcon = AppAssetIcon(
                    AssetsManager.downloadIcon,
                    size: AppSizes.sp20,
                    color: colors.buttonForeground,
                  );
                  return PrimaryButton(
                    label: context.tr('certificate_download_pdf'),
                    onPressed: cubit.downloadPdf,
                    leading: isRtl ? null : downloadIcon,
                    trailing: isRtl ? downloadIcon : null,
                  );
                },
              ),
              SizedBox(height: AppSizes.h12),
              Builder(
                builder: (context) {
                  final isRtl =
                      Directionality.of(context) == ui.TextDirection.rtl;
                  final shareIcon = AppAssetIcon(
                    AssetsManager.shareNodesIcon,
                    size: AppSizes.sp20,
                    color: colors.onSurface,
                  );
                  return SecondaryButton(
                    onPressed: () => AppShare.shareCertificate(
                      courseTitle:
                          context.displayText(state.courseTitleKey),
                      pdfUrl: state.pdfUrl,
                      certificateId: state.certificateId,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!isRtl) ...[
                          shareIcon,
                          SizedBox(width: AppSizes.p8),
                        ],
                        Flexible(
                          child: Text(
                            context.tr('certificate_share'),
                            style: StylesManager.buttonLabel(colors.onSurface),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isRtl) ...[
                          SizedBox(width: AppSizes.p8),
                          shareIcon,
                        ],
                      ],
                    ),
                  );
                },
              ),
            ],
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
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.r16),
            child: AspectRatio(
              aspectRatio: 1.35,
              child: Image.asset(
                AssetsManager.certificateImage,
                fit: BoxFit.cover,
                matchTextDirection: false,
              ),
            ),
          ),
          SizedBox(height: AppSizes.h20),
          Text(
            context.tr('course_completion_title'),
            textAlign: TextAlign.center,
            style: StylesManager.languageLabel(colors.onSurface).copyWith(
              fontSize: AppSizes.sp18,
              fontWeight: FontWeight.w800,
              height: 1.35,
            ),
          ),
          SizedBox(height: AppSizes.h10),
          Text(
            context.tr(
              'certificate_body',
              args: [context.displayText(state.courseTitleKey)],
            ),
            textAlign: TextAlign.center,
            style: StylesManager.subtitleRegular(colors.subtitle).copyWith(
              fontSize: AppSizes.sp13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
