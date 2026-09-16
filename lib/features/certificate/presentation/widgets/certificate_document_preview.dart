import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/utils/remote_file_actions.dart';
import 'package:elite_academy/core/widgets/app_remote_image.dart';

class CertificateDocumentPreview extends StatelessWidget {
  const CertificateDocumentPreview({
    super.key,
    required this.pdfUrl,
    this.imageUrl,
    this.studentName,
    this.courseTitle,
    this.certificateNumber,
    this.issuedAt,
    this.grade,
  });

  final String? pdfUrl;
  final String? imageUrl;
  final String? studentName;
  final String? courseTitle;
  final String? certificateNumber;
  final DateTime? issuedAt;
  final double? grade;

  static bool hasUsablePdf(String? url) {
    return RemoteFileActions.resolveUrl(url) != null;
  }

  @override
  Widget build(BuildContext context) {
    final image =
        AppRemoteImage.isUsableNetworkUrl(AppRemoteImage.normalizeUrl(imageUrl))
        ? AppRemoteImage.normalizeUrl(imageUrl)
        : null;

    if (image != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppSizes.r16),
        child: AppRemoteImage(
          src: image,
          width: double.infinity,
          fit: BoxFit.fitWidth,
          matchTextDirection: false,
        ),
      );
    }

    final title = courseTitle?.trim() ?? '';
    final number = certificateNumber?.trim() ?? '';
    final name = studentName?.trim() ?? '';
    if (title.isEmpty && number.isEmpty && name.isEmpty) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(AppSizes.p16),
        decoration: BoxDecoration(
          color: ColorsManager.white,
          borderRadius: BorderRadius.circular(AppSizes.r16),
          border: Border.all(color: ColorsManager.stroke),
        ),
        child: Text(
          'certificate_document_unavailable'.tr(),
          textAlign: TextAlign.center,
          style: StylesManager.subtitleRegular(
            ColorsManager.gray,
          ).copyWith(fontSize: AppSizes.sp13, height: 1.45),
        ),
      );
    }

    return _CertificateDiplomaCard(
      studentName: name,
      courseTitle: title,
      certificateNumber: number,
      issuedAt: issuedAt,
      grade: grade,
    );
  }
}

class _CertificateDiplomaCard extends StatelessWidget {
  const _CertificateDiplomaCard({
    required this.studentName,
    required this.courseTitle,
    required this.certificateNumber,
    required this.issuedAt,
    required this.grade,
  });

  final String studentName;
  final String courseTitle;
  final String certificateNumber;
  final DateTime? issuedAt;
  final double? grade;

  @override
  Widget build(BuildContext context) {
    final issued = issuedAt == null
        ? ''
        : DateFormat.yMMMMd(context.locale.toString()).format(issuedAt!.toLocal());
    final gradeText = grade == null
        ? ''
        : grade!.toStringAsFixed(grade! % 1 == 0 ? 0 : 1);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: ColorsManager.primary,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.black.withValues(alpha: 0.08),
            blurRadius: AppSizes.w(16),
            offset: Offset(0, AppSizes.h(6)),
          ),
        ],
      ),
      padding: EdgeInsets.all(AppSizes.p6),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFBF7EE),
          borderRadius: BorderRadius.circular(AppSizes.r12),
          border: Border.all(color: ColorsManager.accent, width: 1.4),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: AppSizes.p16,
          vertical: AppSizes.h16,
        ),
        child: Column(
          children: [
            Image.asset(
              AssetsManager.appLogo,
              height: AppSizes.h(36),
              fit: BoxFit.contain,
              matchTextDirection: false,
            ),
            SizedBox(height: AppSizes.h8),
            Text(
              'app_title'.tr(),
              textAlign: TextAlign.center,
              style: StylesManager.subtitleRegular(
                ColorsManager.primary,
              ).copyWith(
                fontSize: AppSizes.sp12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
              ),
            ),
            SizedBox(height: AppSizes.h10),
            Text(
              'certificate_of_completion'.tr(),
              textAlign: TextAlign.center,
              style: StylesManager.languageLabel(ColorsManager.primary).copyWith(
                fontSize: AppSizes.sp18,
                fontWeight: FontWeight.w800,
                height: 1.25,
              ),
            ),
            if (studentName.isNotEmpty) ...[
              SizedBox(height: AppSizes.h12),
              Text(
                'certificate_awarded_to'.tr(),
                textAlign: TextAlign.center,
                style: StylesManager.subtitleRegular(
                  ColorsManager.gray,
                ).copyWith(fontSize: AppSizes.sp12),
              ),
              SizedBox(height: AppSizes.h4),
              Text(
                studentName,
                textAlign: TextAlign.center,
                style: StylesManager.languageLabel(ColorsManager.primary)
                    .copyWith(
                      fontSize: AppSizes.sp20,
                      fontWeight: FontWeight.w800,
                      height: 1.3,
                    ),
              ),
            ],
            if (courseTitle.isNotEmpty) ...[
              SizedBox(height: AppSizes.h12),
              Text(
                'certificate_verify_course_label'.tr(),
                textAlign: TextAlign.center,
                style: StylesManager.subtitleRegular(
                  ColorsManager.gray,
                ).copyWith(fontSize: AppSizes.sp11),
              ),
              SizedBox(height: AppSizes.h4),
              Text(
                courseTitle.trOrRaw(),
                textAlign: TextAlign.center,
                style: StylesManager.languageLabel(ColorsManager.primary)
                    .copyWith(
                      fontSize: AppSizes.sp15,
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                    ),
              ),
            ],
            if (gradeText.isNotEmpty) ...[
              SizedBox(height: AppSizes.h10),
              Text(
                '${'certificate_verify_grade_label'.tr()}: $gradeText',
                textAlign: TextAlign.center,
                style: StylesManager.subtitleRegular(
                  ColorsManager.primary,
                ).copyWith(
                  fontSize: AppSizes.sp13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            SizedBox(height: AppSizes.h16),
            Row(
              children: [
                Expanded(
                  child: _MetaBlock(
                    label: 'certificate_verify_number_label'.tr(),
                    value: certificateNumber,
                  ),
                ),
                SizedBox(width: AppSizes.p10),
                Expanded(
                  child: _MetaBlock(
                    label: 'certificate_verify_issued_label'.tr(),
                    value: issued,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaBlock extends StatelessWidget {
  const _MetaBlock({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    if (value.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          style: StylesManager.subtitleRegular(
            ColorsManager.gray,
          ).copyWith(fontSize: AppSizes.sp10),
        ),
        SizedBox(height: AppSizes.h4),
        Text(
          value,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: StylesManager.subtitleRegular(
            ColorsManager.primary,
          ).copyWith(fontSize: AppSizes.sp11, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
