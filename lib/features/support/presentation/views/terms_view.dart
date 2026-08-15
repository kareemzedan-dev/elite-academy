import 'package:flutter/material.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/features/support/domain/support_demo_data.dart';
import 'package:elite_academy/features/support/presentation/views/legal_document_view.dart';

class TermsView extends StatelessWidget {
  const TermsView({super.key});

  static const String routeName = '/terms';

  @override
  Widget build(BuildContext context) {
    return LegalDocumentView(
      titleKey: 'terms_and_conditions',
      bannerTextKey: 'terms_banner',
      bannerAsset: AssetsManager.termsIllustration,
      introKey: 'terms_intro',
      sections: SupportDemoData.termsSections,
    );
  }
}
