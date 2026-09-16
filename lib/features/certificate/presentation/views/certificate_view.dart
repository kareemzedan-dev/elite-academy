import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failure_message.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/utils/remote_file_actions.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/secondary_button.dart';
import 'package:elite_academy/features/certificate/domain/entities/certificate_entity.dart';
import 'package:elite_academy/features/certificate/domain/usecases/get_certificate_by_id_usecase.dart';
import 'package:elite_academy/features/certificate/domain/usecases/get_certificates_usecase.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/session_cubit.dart';
import 'package:elite_academy/features/certificate/presentation/cubits/certificate_cubit.dart';
import 'package:elite_academy/features/certificate/presentation/widgets/certificate_document_preview.dart';

class CertificateView extends StatelessWidget {
  const CertificateView({
    super.key,
    this.certificateId,
    this.courseId,
    this.courseTitle,
  });

  static const String routeName = '/certificate';

  final String? certificateId;
  final String? courseId;
  final String? courseTitle;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CertificateCubit(
        getCertificatesUseCase: context.read<GetCertificatesUseCase>(),
        getCertificateByIdUseCase: context.read<GetCertificateByIdUseCase>(),
        certificateId: certificateId,
        courseId: courseId,
        courseTitle: courseTitle,
      )..load(),
      child: const _CertificateBody(),
    );
  }
}

class _CertificateBody extends StatelessWidget {
  const _CertificateBody();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return BlocBuilder<CertificateCubit, CertificateState>(
      builder: (context, state) {
        final certificate = state.certificate;
        final hasPdf = CertificateDocumentPreview.hasUsablePdf(
          certificate?.documentUrl,
        );

        return FeatureSheetScaffold(
          title: context.tr('certificate_title'),
          backStyle: FeatureBackStyle.navy,
          footer:
              state.status == CertificateStatus.loaded &&
                  certificate != null &&
                  hasPdf
              ? SafeArea(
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
                        PrimaryButton(
                          label: context.tr('certificate_download_pdf'),
                          onPressed: () => RemoteFileActions.download(
                            context,
                            rawUrl: certificate.documentUrl,
                            fileName:
                                '${state.courseTitle.isEmpty ? 'certificate' : state.courseTitle}.pdf',
                          ),
                          leading: _rtl(context)
                              ? null
                              : AppAssetIcon(
                                  AssetsManager.downloadIcon,
                                  size: AppSizes.sp20,
                                  color: colors.buttonForeground,
                                ),
                          trailing: _rtl(context)
                              ? AppAssetIcon(
                                  AssetsManager.downloadIcon,
                                  size: AppSizes.sp20,
                                  color: colors.buttonForeground,
                                )
                              : null,
                        ),
                        SizedBox(height: AppSizes.h12),
                        SecondaryButton(
                          onPressed: () => RemoteFileActions.share(
                            context,
                            rawUrl: certificate.documentUrl,
                            fileName:
                                '${state.courseTitle.isEmpty ? 'certificate' : state.courseTitle}.pdf',
                            text: context.displayText(state.courseTitle),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  context.tr('certificate_share'),
                                  style: StylesManager.buttonLabel(
                                    colors.onSurface,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              SizedBox(width: AppSizes.p8),
                              AppAssetIcon(
                                AssetsManager.shareNodesIcon,
                                size: AppSizes.sp20,
                                color: colors.onSurface,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : null,
          body: switch (state.status) {
            CertificateStatus.loading => const Center(
              child: CircularProgressIndicator(),
            ),
            CertificateStatus.error => Center(
              child: TextButton.icon(
                onPressed: context.read<CertificateCubit>().load,
                icon: const Icon(Icons.refresh),
                label: Text(failureMessage(state.failure!)),
              ),
            ),
            CertificateStatus.empty => _CertificatePending(
              courseTitle: state.courseTitle,
            ),
            CertificateStatus.loaded => _CertificateLoaded(
              certificate: certificate!,
              courseTitle: state.courseTitle,
            ),
          },
        );
      },
    );
  }

  bool _rtl(BuildContext context) =>
      Directionality.of(context) == ui.TextDirection.rtl;
}

class _CertificatePending extends StatelessWidget {
  const _CertificatePending({required this.courseTitle});

  final String courseTitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return ListView(
      padding: EdgeInsetsDirectional.only(
        start: AppSizes.p20,
        end: AppSizes.p20,
        top: AppSizes.h24,
        bottom: AppSizes.h16,
      ),
      children: [
        Image.asset(
          AssetsManager.certificateImage,
          height: AppSizes.h(180),
          fit: BoxFit.contain,
          matchTextDirection: false,
        ),
        SizedBox(height: AppSizes.h20),
        Text(
          context.tr('certificate_pending_title'),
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
            'certificate_pending_body',
            args: [
              courseTitle.trim().isEmpty
                  ? context.tr('certificate_title')
                  : context.displayText(courseTitle),
            ],
          ),
          textAlign: TextAlign.center,
          style: StylesManager.subtitleRegular(
            colors.subtitle,
          ).copyWith(fontSize: AppSizes.sp13, height: 1.5),
        ),
      ],
    );
  }
}

class _CertificateLoaded extends StatelessWidget {
  const _CertificateLoaded({
    required this.certificate,
    required this.courseTitle,
  });

  final CertificateEntity certificate;
  final String courseTitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final sessionName = context.watch<SessionCubit>().state.displayName;
    final studentName = (certificate.studentName?.trim().isNotEmpty ?? false)
        ? certificate.studentName
        : sessionName;

    return ListView(
      padding: EdgeInsetsDirectional.only(
        start: AppSizes.p20,
        end: AppSizes.p20,
        top: AppSizes.h16,
        bottom: AppSizes.h16,
      ),
      children: [
        CertificateDocumentPreview(
          pdfUrl: certificate.documentUrl,
          imageUrl: certificate.imageUrl,
          studentName: studentName,
          courseTitle: courseTitle.isEmpty
              ? certificate.courseTitle
              : courseTitle,
          certificateNumber: certificate.certificateNumber,
          issuedAt: certificate.issuedAt,
          grade: certificate.grade,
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
            args: [
              context.displayText(
                courseTitle.isEmpty
                    ? certificate.certificateNumber
                    : courseTitle,
              ),
            ],
          ),
          textAlign: TextAlign.center,
          style: StylesManager.subtitleRegular(
            colors.subtitle,
          ).copyWith(fontSize: AppSizes.sp13, height: 1.5),
        ),
      ],
    );
  }
}
