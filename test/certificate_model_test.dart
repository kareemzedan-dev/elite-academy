import 'package:flutter_test/flutter_test.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/utils/remote_file_actions.dart';
import 'package:elite_academy/core/widgets/app_remote_image.dart';
import 'package:elite_academy/core/widgets/in_app_attachment_open.dart';
import 'package:elite_academy/features/certificate/data/models/certificate_model.dart';
import 'package:elite_academy/features/certificate/domain/entities/certificate_item.dart';
import 'package:elite_academy/features/certificate/presentation/widgets/certificate_document_preview.dart';
import 'package:elite_academy/features/course_details/presentation/views/pdf_viewer_view.dart';

void main() {
  const hostedPdf =
      'https://res.cloudinary.com/demo/image/upload/v1/certificates/CERT-DEMO.pdf';

  const placeholderPdf =
      'https://example.com/certificates/placeholder-cert.pdf';

  Map<String, dynamic> payload({Object? pdfUrl = hostedPdf}) {
    return {
      '_id': '6aa47fe189e61553648b2e58',
      'courseId': {
        '_id': '6aa47fe177009de95ba75a0f',
        'title': 'Flutter Development Bootcamp',
      },
      'userId': '6aa303ee89e6155364895589',
      'certificateNumber': 'CERT-SEED-A1',
      'createdAt': '2026-09-11T22:25:37.744Z',
      'grade': 100,
      'issuedAt': '2026-09-11T22:25:37.744Z',
      'pdfUrl': pdfUrl,
      'updatedAt': '2026-09-11T23:57:51.632Z',
    };
  }

  test('maps API pdfUrl onto documentUrl for display/download/share', () {
    final model = CertificateModel.fromJson(payload());

    expect(model.pdfUrl, hostedPdf);
    expect(model.documentUrl, hostedPdf);
    expect(model.imageUrl, isNull);
    expect(CertificateItem.fromEntity(model).pdfUrl, hostedPdf);
    expect(CertificateItem.fromEntity(model).certificateNumber, 'CERT-SEED-A1');
    expect(CertificateItem.fromEntity(model).titleKey, 'Flutter Development Bootcamp');
  });

  test('accepts a hosted Cloudinary PDF path as a usable document URL', () {
    expect(AppRemoteImage.isUsableNetworkUrl(hostedPdf), isTrue);
    expect(RemoteFileActions.resolveUrl(hostedPdf), hostedPdf);
    expect(CertificateDocumentPreview.hasUsablePdf(hostedPdf), isTrue);
  });

  test('does not use the mockup PNG as the certificate source', () {
    final item = CertificateItem.fromEntity(
      CertificateModel.fromJson(payload()),
    );
    expect(item.certificateAsset, isEmpty);
    expect(item.certificateAsset, isNot(AssetsManager.certificateImage));
  });

  test('classifies Cloudinary /image/upload/*.pdf as an in-app PDF', () {
    expect(
      InAppAttachmentOpen.kindOf(fileName: 'cert.pdf', url: hostedPdf),
      InAppAttachmentKind.pdf,
    );
    final loadUri = inAppPdfLoadUri(Uri.parse(hostedPdf));
    expect(loadUri.host, 'mozilla.github.io');
    expect(loadUri.path, contains('pdf.js'));
    expect(loadUri.queryParameters['file'], hostedPdf);
    expect(loadUri.fragment, contains('zoom=page-width'));
    expect(loadUri.fragment, contains('pagemode=none'));
  });

  test('null and placeholder pdfUrl keep unavailable behavior', () {
    expect(
      CertificateDocumentPreview.hasUsablePdf(
        CertificateModel.fromJson(payload(pdfUrl: null)).documentUrl,
      ),
      isFalse,
    );
    expect(
      CertificateDocumentPreview.hasUsablePdf(
        CertificateModel.fromJson(payload(pdfUrl: placeholderPdf)).documentUrl,
      ),
      isFalse,
    );
    expect(AppRemoteImage.isUsableNetworkUrl(placeholderPdf), isFalse);
    expect(RemoteFileActions.resolveUrl(placeholderPdf), isNull);
  });
}
