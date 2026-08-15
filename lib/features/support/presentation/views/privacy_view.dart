import 'package:flutter/material.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/features/support/domain/support_demo_data.dart';
import 'package:elite_academy/features/support/presentation/views/legal_document_view.dart';

class PrivacyView extends StatelessWidget {
  const PrivacyView({super.key});

  static const String routeName = '/privacy';

  @override
  Widget build(BuildContext context) {
    return const LegalDocumentView(
      titleKey: 'privacy_title',
      bannerTextKey: 'privacy_banner',
      bannerAsset: AssetsManager.privacyIllustration,
      sections: SupportDemoData.privacySections,
    );
  }
}
