enum ServicePricingType { quote, fixed }

enum ServiceFormType {
  /// Description textarea + optional file upload (projects / powerpoint / registration).
  customQuote,

  /// Thesis title + file upload → payment.
  thesis,

  /// Subject, level, sessions → payment.
  lessons,
}

class ServiceFormField {
  const ServiceFormField({
    required this.key,
    this.type = 'text',
    this.required = false,
    this.label = '',
  });

  final String key;
  final String type;
  final bool required;
  final String label;

  bool get isFile {
    final normalized = type.toLowerCase();
    return normalized == 'file' ||
        normalized == 'image' ||
        normalized == 'upload';
  }
}

class ServiceDetailRow {
  const ServiceDetailRow({
    required this.labelKey,
    required this.valueKey,
  });

  final String labelKey;
  final String valueKey;
}

class ServiceItem {
  const ServiceItem({
    required this.id,
    required this.titleKey,
    required this.imageAsset,
    required this.descriptionKey,
    required this.pricingType,
    required this.formType,
    required this.detailsCtaKey,
    this.listPrice,
    this.startingPrice,
    this.infoBoxKey,
    this.detailRows = const [],
    this.formTitleKey = 'service_request_title',
    this.formSubmitKey = 'service_request_continue_payment',
    this.descriptionLabelKey,
    this.descriptionHintKey,
    this.uploadLabelKey,
    this.uploadHintTitleKey,
    this.organizationId,
    this.requestFormFields = const [],
  });

  final String id;
  final String titleKey;
  final String imageAsset;
  final String descriptionKey;
  final ServicePricingType pricingType;
  final ServiceFormType formType;
  final String detailsCtaKey;
  /// Price shown on the services grid card (may differ from footer).
  final String? listPrice;
  final String? startingPrice;
  final String? infoBoxKey;
  final List<ServiceDetailRow> detailRows;
  final String formTitleKey;
  final String formSubmitKey;
  final String? descriptionLabelKey;
  final String? descriptionHintKey;
  final String? uploadLabelKey;
  final String? uploadHintTitleKey;

  /// Present on organization-catalog services; absent on academy marketplace.
  final String? organizationId;

  /// Backend `requestFormFieldsSchema` — keys like `topic` must be posted as-is.
  final List<ServiceFormField> requestFormFields;

  bool get isQuote => pricingType == ServicePricingType.quote;

  /// Academy marketplace product flow (dashboard services screen).
  bool get isMarketplaceService {
    final orgId = organizationId?.trim();
    return orgId == null || orgId.isEmpty;
  }
}
