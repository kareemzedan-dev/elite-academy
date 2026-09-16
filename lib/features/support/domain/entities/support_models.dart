class FaqItem {
  const FaqItem({required this.questionKey, required this.answerKey});

  final String questionKey;
  final String answerKey;
}

class LegalSection {
  const LegalSection({required this.titleKey, required this.bodyKey});

  final String titleKey;
  final String bodyKey;
}

class ContactChannel {
  const ContactChannel({
    required this.titleKey,
    required this.subtitleKey,
    required this.iconAsset,
    this.uri,
  });

  final String titleKey;
  final String subtitleKey;
  final String iconAsset;
  final Uri? uri;
}
