import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/utils/remote_file_actions.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/secondary_button.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/session_cubit.dart';
import 'package:elite_academy/features/certificate/domain/entities/certificate_item.dart';
import 'package:elite_academy/features/certificate/presentation/widgets/certificate_document_preview.dart';
import 'package:elite_academy/features/checkout/domain/entities/order_summary_data.dart';
import 'package:elite_academy/features/checkout/presentation/widgets/order_course_card.dart';

class CertificatePreviewView extends StatelessWidget {
  const CertificatePreviewView({super.key, required this.item});

  static const String routeName = '/certificate-preview';

  final CertificateItem item;

  Future<void> _downloadPdf(BuildContext context) async {
    await RemoteFileActions.download(
      context,
      rawUrl: item.pdfUrl,
      fileName: '${item.titleKey}.pdf',
    );
  }

  Future<void> _sharePdf(BuildContext context) async {
    await RemoteFileActions.share(
      context,
      rawUrl: item.pdfUrl,
      fileName: '${item.titleKey}.pdf',
      text: context.displayText(item.titleKey),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasPdfUrl = CertificateDocumentPreview.hasUsablePdf(item.pdfUrl);
    final sessionName = context.watch<SessionCubit>().state.displayName;
    final studentName = (item.studentName?.trim().isNotEmpty ?? false)
        ? item.studentName
        : sessionName;
    final summary = OrderSummaryData(
      titleKey: item.titleKey,
      imageAsset: item.thumbnailAsset,
      price: '0.00',
      rating: item.rating,
      maxRating: item.maxRating,
      lecturesCount: item.lecturesCount,
      hoursCount: item.hoursCount,
      payment: OrderSummaryData.pendingPayment,
    );

    return FeatureSheetScaffold(
      title: 'certificate_preview_title'.tr(),
      backStyle: FeatureBackStyle.navy,
      body: ListView(
        padding: EdgeInsetsDirectional.only(
          start: AppSizes.p20,
          end: AppSizes.p20,
          top: AppSizes.h16,
          bottom: AppSizes.h24,
        ),
        children: [
          OrderCourseCard(data: summary),
          SizedBox(height: AppSizes.h16),
          Divider(color: colors.divider, height: 1),
          SizedBox(height: AppSizes.h16),
          CertificateDocumentPreview(
            pdfUrl: item.pdfUrl,
            imageUrl: item.certificateAsset,
            studentName: studentName,
            courseTitle: item.titleKey,
            certificateNumber: item.certificateNumber,
            issuedAt: item.issuedAt,
            grade: item.grade,
          ),
          if (hasPdfUrl) ...[
            SizedBox(height: AppSizes.h24),
            PrimaryButton(
              label: 'certificate_download_pdf'.tr(),
              height: AppSizes.h48,
              onPressed: () => _downloadPdf(context),
              trailing: AppAssetIcon(
                AssetsManager.downloadIcon,
                size: AppSizes.sp18,
                color: colors.buttonForeground,
              ),
            ),
          ],
          if (hasPdfUrl) ...[
            SizedBox(height: AppSizes.h12),
            SecondaryButton(
              height: AppSizes.h48,
              onPressed: () => _sharePdf(context),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      'certificate_share'.tr(),
                      style: StylesManager.buttonLabel(
                        colors.onSurface,
                      ).copyWith(fontSize: AppSizes.sp14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(width: AppSizes.p8),
                  AppAssetIcon(
                    AssetsManager.shareNodesIcon,
                    size: AppSizes.sp18,
                    color: colors.onSurface,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
