import 'package:share_plus/share_plus.dart';
import 'package:elite_academy/core/network/api_constants.dart';
import 'package:elite_academy/core/widgets/app_remote_image.dart';

/// System share sheet used by course / certificate / referral screens.
class AppShare {
  AppShare._();

  static Future<void> shareText(
    String text, {
    String? subject,
  }) async {
    final value = text.trim();
    if (value.isEmpty) return;
    await SharePlus.instance.share(
      ShareParams(
        text: value,
        subject: subject?.trim().isEmpty == true ? null : subject?.trim(),
      ),
    );
  }

  static Future<void> shareCourse({
    required String title,
    String? courseId,
  }) {
    final id = courseId?.trim() ?? '';
    final link = id.isEmpty
        ? ApiConstants.baseUrl
        : '${ApiConstants.baseUrl}/courses/$id';
    final name = title.trim().isEmpty ? 'Elite Academy' : title.trim();
    return shareText(
      '$name\n$link',
      subject: name,
    );
  }

  static Future<void> shareReferralCode(String code) {
    final value = code.trim();
    if (value.isEmpty) return Future<void>.value();
    return shareText(
      'Join Elite Academy with my referral code: $value\n${ApiConstants.baseUrl}',
      subject: 'Elite Academy referral',
    );
  }

  static Future<void> shareCertificate({
    required String courseTitle,
    String? pdfUrl,
    String? certificateId,
  }) {
    final title = courseTitle.trim().isEmpty
        ? 'Elite Academy certificate'
        : courseTitle.trim();
    final pdf = AppRemoteImage.normalizeUrl(pdfUrl) ?? pdfUrl?.trim();
    if (pdf != null &&
        pdf.isNotEmpty &&
        AppRemoteImage.isUsableNetworkUrl(pdf)) {
      return shareText(
        'I earned a certificate for "$title"\n$pdf',
        subject: title,
      );
    }
    final id = certificateId?.trim() ?? '';
    final link = id.isEmpty
        ? ApiConstants.baseUrl
        : '${ApiConstants.baseUrl}/certificates/$id';
    return shareText(
      'I earned a certificate for "$title"\n$link',
      subject: title,
    );
  }
}
