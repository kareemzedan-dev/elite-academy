import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_share.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/app_remote_image.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/secondary_button.dart';
import 'package:elite_academy/features/certificate/domain/entities/certificate_item.dart';
import 'package:elite_academy/features/checkout/domain/entities/order_summary_data.dart';
import 'package:elite_academy/features/checkout/presentation/widgets/order_course_card.dart';

class CertificatePreviewView extends StatelessWidget {
  const CertificatePreviewView({super.key, required this.item});

  static const String routeName = '/certificate-preview';

  final CertificateItem item;

  Future<void> _openPdf(BuildContext context) async {
    final raw = item.pdfUrl?.trim() ?? '';
    final resolved = AppRemoteImage.normalizeUrl(raw) ?? raw;
    if (!AppRemoteImage.isUsableNetworkUrl(resolved)) return;

    final uri = Uri.tryParse(resolved);
    if (uri == null) return;

    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasPdfUrl = AppRemoteImage.isUsableNetworkUrl(
      AppRemoteImage.normalizeUrl(item.pdfUrl) ?? item.pdfUrl,
    );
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
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.r16),
            child: AppRemoteImage.isAssetPath(item.certificateAsset)
                ? Image.asset(
                    item.certificateAsset,
                    width: double.infinity,
                    fit: BoxFit.fitWidth,
                    matchTextDirection: false,
                  )
                : AppRemoteImage(
                    src: item.certificateAsset,
                    width: double.infinity,
                    fit: BoxFit.fitWidth,
                    matchTextDirection: false,
                    placeholder: AssetsManager.certificateImage,
                  ),
          ),
          if (item.grade != null) ...[
            SizedBox(height: AppSizes.h12),
            Text(
              '${'certificate_verify_grade_label'.tr()}: ${item.grade!.toStringAsFixed(item.grade! % 1 == 0 ? 0 : 1)}',
              style: StylesManager.subtitleRegular(colors.subtitle)
                  .copyWith(fontSize: AppSizes.sp13),
            ),
          ],
          if (hasPdfUrl) ...[
            SizedBox(height: AppSizes.h24),
            PrimaryButton(
              label: 'certificate_download_pdf'.tr(),
              height: AppSizes.h48,
              onPressed: () => _openPdf(context),
              trailing: AppAssetIcon(
                AssetsManager.downloadIcon,
                size: AppSizes.sp18,
                color: colors.buttonForeground,
              ),
            ),
          ],
          SizedBox(height: hasPdfUrl ? AppSizes.h12 : AppSizes.h24),
          SecondaryButton(
            height: AppSizes.h48,
            onPressed: () => AppShare.shareCertificate(
              courseTitle: context.displayText(item.titleKey),
              pdfUrl: item.pdfUrl,
              certificateId: item.id,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    'certificate_share'.tr(),
                    style: StylesManager.buttonLabel(colors.onSurface)
                        .copyWith(fontSize: AppSizes.sp14),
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
      ),
    );
  }
}
